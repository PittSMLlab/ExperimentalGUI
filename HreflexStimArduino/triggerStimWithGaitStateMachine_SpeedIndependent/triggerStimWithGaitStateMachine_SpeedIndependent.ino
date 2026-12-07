// triggerStimWithGaitStateMachine_SpeedIndependent.ino
// Stimulate the tibial nerve bilaterally for H-reflex measurement
// during split-belt treadmill adaptation.
//
// Accepts serial commands from NirsHreflexArduinoOpenLoopWithAudio.m
// to gate per-stride stimulation, and runs an on-board gait event state
// machine so that stim timing is independent of MATLAB loop rate. Uses
// an exponentially updated single-stance duration estimate to target
// 50% of single stance. Stance is detected from the raw analog force
// signal with Schmitt-trigger hysteresis (threshFzUp/threshFzDown) and
// a per-leg debounce timer; an outlier clamp rejects physiologically
// implausible single-stance durations before they corrupt the estimate.
//
// Date started: 26 Mar. 2024
// Authors: SL, NWB

// -------------------------- Pin Definitions --------------------------
const int pinInFzL  = A0; // left force plate sensor input
const int pinOutStimL  = 9; // left stimulation output
const int pinOutViconL = 12; // left Vicon sync output
const int pinInFzR  = A1; // right force plate sensor input
const int pinOutStimR  = 8; // right stimulation output
const int pinOutViconR = 11; // right Vicon sync output

// -------------------------- Constants & Parameters ------------------
// z-axis force threshold in DAQ bits (estimated by observing the
// z-axis force plate voltages during walking and converting to bits
// based on 10-bit ADC; we also verified that the Arduino-read bits
// are comparable to what we expect given the Vicon-read voltages,
// although we found a small bias)
// TODO: it may be necessary to increase to account for left FP noise
// and higher baud rate in Arduino than in MATLAB (more susceptible to
// false gait event detection)
const int threshFzUp   = 30;  // force threshold (bits), stance upper
const int threshFzDown = 2;   // force threshold (bits), stance lower
const int durStimPulse = 20;  // stimulation pulse duration (ms)
// de-bouncing time constant (ms); applied per leg against that leg's own
// timeSinceStanceChange only (see updateGaitEventStateMachine()). Do
// not add a contralateral-leg term: it couples the debounce to double-
// support duration and silently discards genuine toe-offs when double
// support is short (see studies/SpinalAdapt/README.md). Each leg's own
// stance and swing intervals are far longer than timeDebounce, so this
// still rejects a genuine same-leg double-detect.
const unsigned long timeDebounce   = 100;
const float percentSS2Stim = 0.5;  // 50% of single stance phase
const float alpha    = 0.7;  // smoothing factor (0 < alpha <= 1)
// physiologic single-stance duration window (ms) for the EWMA outlier
// clamp. Anchored on Liu et al. 2014 normative single stance (363-426 ms
// across speeds) and deliberately widened for slow ramp strides and for
// slower / more asymmetric clinical gait (chronic stroke, older adults).
// STARTING VALUES: re-check against pilot data and broaden if real
// strides are rejected for clinical populations.
const unsigned long durSSMinValid = 100;  // ms; reject double-detects
const unsigned long durSSMaxValid = 1000; // ms; reject missed/rest events
// how far past the 50% target a pending gate may still fire (fraction of
// estSS); matches the +/-5% acceptance window in
// HreflexStimArduino/README.md, so a gate that would land outside
// acceptance is dropped (echoed as 'D') instead of fired late.
const float pctSSLateTolerance = 0.05;
// oldest a pending gate may be before it expires unfired, as a multiple
// of the current single-stance estimate (see triggerStimulation()); a
// normal gate lives DS + percentSS2Stim*estSS, so 1.5x estSS comfortably
// covers up to 1.5 stances of pure wait while staying under one full
// stride (2*(DS+SS)) at any walkable cadence -- unlike a fixed-ms bound,
// this scales across walking speeds and slower clinical gait (see
// durSSMinValid/durSSMaxValid comment) without needing to be re-tuned.
const float durGateMaxAgeFactor = 1.5;
const float alphaLPF = 0.02; // low-pass filter smoothing (0 < alpha << 1)
const unsigned long intervalLog = 5; // ms between CSV logs
unsigned long timeLastLog = 0;

// -------------------------- Global Variables ------------------------
// gait event state variables
bool isCurrStanceL = false; // is current step left foot stance?
bool isCurrStanceR = false; // is current step right foot stance?
bool isPrevStanceL = false; // is previous step left foot stance?
bool isPrevStanceR = false; // is previous step right foot stance?
bool LHS = false;           // is there a left heel strike event?
bool RHS = false;           // is there a right heel strike event?
bool LTO = false;           // is there a left toe off event?
bool RTO = false;           // is there a right toe off event?

// continuous filtered forces
float filtL = 0;
float filtR = 0;

// timing variables (in ms)
unsigned long timeLHS = 0;  // time of most recent LHS events
unsigned long timeRHS = 0;  // time of most recent RHS events
unsigned long timeLTO = 0;  // time of most recent LTO events
unsigned long timeRTO = 0;  // time of most recent RTO events
unsigned long timeSinceLTO = 0; // time since LTO event
unsigned long timeSinceRTO = 0; // time since RTO event
// time when isCurrStance changes
unsigned long timeStanceChangeL = 0;
unsigned long timeStanceChangeR = 0;
// time elapsed since isCurrStance changed
unsigned long timeSinceStanceChangeL = 0;
unsigned long timeSinceStanceChangeR = 0;
// initial delay estimates for stimulation (ms)
unsigned long timeTargetStimL = 198;
unsigned long timeTargetStimR = 198;

// single stance duration estimates & measured durations
// NOTE: initial estimate set based on normative data from Liu et al.
// 2014 (Gait & Posture), which includes mean "normal" velocity of
// 1.17+/-0.14 m/s (N=95, 34.9+/-11.8 years), mean gait cycle
// duration of 1062.02 ms, and mean percentage of single stance of
// 37.34% (Table 4) giving 396.6 ms in single stance, 426.0 ms (slow
// speed) or 362.9 ms (fast). These values are comparable to those of
// Hebenstreit et al. 2015 (Human Movement Science). Using a better
// initial estimate may improve stimulation timing precision of the
// first few strides within a trial.
float estSSL = 396.6; // estimated single stance duration (ms)
float estSSR = 396.6;
unsigned long durSSL = 397; // measured single stance duration (ms)
unsigned long durSSR = 397;

// stimulation control flags
// int freqStim = 1;                 // temporary stride frequency of stimulation for development
// bool canStimL = false;            // is stimulation allowed at this time?
// bool canStimR = false;            // is stimulation allowed at this time?
bool shouldStimL = false;         // should stimulate left leg this stride?
bool shouldStimR = false;         // should stimulate right leg this stride?
bool shouldRunSM = false;         // should run gait event state machine?
bool isStimmingL = false;         // is the left stimulator currently on?
bool isStimmingR = false;         // is the right stimulator currently on?
unsigned long timeStimStartL = 0; // time when left stimulation started
unsigned long timeStimStartR = 0; // time when right stimulation started
unsigned long timeGateL = 0;      // millis() when shouldStimL was last set
unsigned long timeGateR = 0;      // millis() when shouldStimR was last set

// gait phase & step counts
// gait phase: 0 = initial double support, 1 = single L support,
// 2 = single R support, 3 = double support from single L support,
// 4 = double support from single R support
int phase     = 0;
int numStepsL = 0; // left step counter
int numStepsR = 0; // right step counter

// serial communication variable
int command = 0;

// -------------------------- Setup -----------------------------------
void setup()
{
  Serial.begin(115200);
  // ensure pins are properly set for output
  pinMode(pinOutStimL, OUTPUT);
  pinMode(pinOutViconL, OUTPUT);
  pinMode(pinOutStimR, OUTPUT);
  pinMode(pinOutViconR, OUTPUT);
}

// -------------------------- Main Loop -------------------------------
// Service serial commands, run gait detection and stim triggering while
// the state machine is enabled, and always time out active stim pulses.
void loop()
{
  processSerialCommands();
  if (shouldRunSM) // if should run the gait event state machine, ...
  {
    updateGaitEventStateMachine();
    triggerStimulation();
  }
  handleStimulationTimeout();
  // logForceCSV();
}

// -------------------------- Serial Communication --------------------
// Read one byte from MATLAB and dispatch: 0 = start state machine,
// 1 = gate left stim, 2 = gate right stim, 3 = stop state machine.
void processSerialCommands()
{
  // check for input from MATLAB
  if (Serial.available())
  {
    command = Serial.read();
    switch (command)
    {
    case 0: // start gait event state machine
      // reset gait event state machine variables at start of trial
      resetStateMachine();
      break;

    case 1: // stimulate the left leg
      shouldStimL = true;
      timeGateL   = millis(); // for the gate-expiry check below
      break;

    case 2: // stimulate the right leg
      shouldStimR = true;
      timeGateR   = millis();
      break;

    case 3: // stop gait event state machine
      shouldRunSM = false;
      // echo a drop for any gate still pending at stop (e.g., the trial
      // ended mid-stance) so MATLAB's accounting identity -- gates sent
      // equals delivered plus dropped -- holds even for a trial stopped
      // before every sent gate resolved; see the dropped-gate schema
      // note in NirsHreflexArduinoOpenLoopWithAudio.m
      if (shouldStimL)
      {
        echoStimRecord('D', 'L', numStepsL, millis(), timeRTO, estSSL);
      }
      if (shouldStimR)
      {
        echoStimRecord('D', 'R', numStepsR, millis(), timeLTO, estSSR);
      }
      // clear any pending gate so a latch from this trial cannot fire on
      // the next trial's first strides
      shouldStimL = false;
      shouldStimR = false;
      break;

    default:
      // unrecognized command; do nothing
      break;
    }
  }
}

// -------------------------- State Machine Reset ---------------------
// Clear the stance flags, phase, step counts and pending gates; set
// shouldRunSM to begin a trial. NOTE: the LHS/RHS/LTO/RTO event flags,
// the event and stance-change times, and the single-stance estimates
// are not reset, so they carry over from the previous trial.
void resetStateMachine()
{
  isCurrStanceL = false;
  isCurrStanceR = false;
  isPrevStanceL = false;
  isPrevStanceR = false;
  phase     = 0;
  numStepsL = 0;
  numStepsR = 0;
  // clear any pending gate so a latch from before this reset cannot fire
  // on the first strides of the new trial
  shouldStimL = false;
  shouldStimR = false;
  shouldRunSM = true;
}

// -------------------------- Median Filter ---------------------------
// Take numSamples analog readings from pin, sort them, and return the
// median. numSamples is clamped to [1, 9] so it stays within samples[].
// NOTE: not called at present.
int medianFilter(int pin, int numSamples = 9)
{
  // use an odd number for a simple median
  int samples[9];
  numSamples = constrain(numSamples, 1, 9); // prevent overflow
  for (int i = 0; i < numSamples; i++)
  {
    samples[i] = analogRead(pin);
    delayMicroseconds(500); // short delay to get distinct samples (2kHz)
  }
  // simple bubble sort
  for (int i = 0; i < numSamples - 1; i++)
  {
    for (int j = i + 1; j < numSamples; j++)
    {
      if (samples[j] < samples[i])
      {
        int temp   = samples[i];
        samples[i] = samples[j];
        samples[j] = temp;
      }
    }
  }
  return samples[numSamples / 2]; // return the median value
}

// -------------------------- Gait Event State Machine ----------------
// Update heel-strike and toe-off event flags from analog force inputs,
// then advance the gait phase. Estimates single-stance duration via
// exponential smoothing for use by triggerStimulation().
void updateGaitEventStateMachine()
{
  // implement gait event state machine to update gait phase
  // NOTE: isPrevStanceL/R are intentionally NOT unconditionally advanced
  // here. Each is only advanced to isCurrStanceL/R once its own
  // debounce-gated event block below accepts the transition, so a
  // transition that the debounce defers this pass is re-compared against
  // the same isPrevStanceL/R next pass instead of being silently lost.

  // read z-axis force plate sensor values to detect new stance phase
  // TODO: consider updating a force data buffer rather than current
  // approach
  // NOTE: the readings are unfiltered; medianFilter() is not applied
  int leftForce  = analogRead(pinInFzL);
  int rightForce = analogRead(pinInFzR);

  // IIR low-pass filter
  // filtL += alphaLPF * (leftForce - filtL);
  // filtR += alphaLPF * (rightForce - filtR);

  // logForceData(leftForce,rightForce);

  // current step is stance if foot in contact with force plate
  if (isCurrStanceL)
  {
    isCurrStanceL = leftForce > threshFzDown;
  }
  else
  {
    isCurrStanceL = leftForce > threshFzUp;
  }
  if (isCurrStanceR)
  {
    isCurrStanceR = rightForce > threshFzDown;
  }
  else
  {
    isCurrStanceR = rightForce > threshFzUp;
  }

  timeSinceStanceChangeL = millis() - timeStanceChangeL;
  timeSinceStanceChangeR = millis() - timeStanceChangeR;

  // update events once this leg's OWN debounce time has passed; each
  // leg's debounce is independent of the other's (see timeDebounce
  // comment above)
  if (isCurrStanceL != isPrevStanceL && timeSinceStanceChangeL > timeDebounce)
  {
    timeStanceChangeL = millis();
    LHS = isCurrStanceL && !isPrevStanceL; // left heel strike detection
    LTO = !isCurrStanceL && isPrevStanceL; // left toe off detection
    isPrevStanceL = isCurrStanceL;
  }
  if (isCurrStanceR != isPrevStanceR && timeSinceStanceChangeR > timeDebounce)
  {
    timeStanceChangeR = millis();
    RHS = isCurrStanceR && !isPrevStanceR; // right heel strike detection
    RTO = !isCurrStanceR && isPrevStanceR; // right toe off detection
    isPrevStanceR = isCurrStanceR;
  }

  // gait event state machine to determine phase transitions
  switch (phase)
  {
  case 0:    // initial double support phase
    if (RTO) // if right toe off, enter left single stance
    {
      phase = 1;
      numStepsR++;        // increment right step count
      timeRTO = millis(); // store time of RTO event
    }
    else if (LTO) // if left toe off, enter right single stance
    {
      phase = 2;
      numStepsL++;        // increment left step count
      timeLTO = millis(); // store time of LTO event
    }
    break;

  case 1:    // left single stance
    if (RHS) // if right heel strike, enter double stance
    {
      phase = 3;
      // TODO: consider reimplementing if beneficial
      // if (LTO) {
      //   // if missed entire phase switch due to short double stance
      //   phase = 2;
      //   numStepsL++;
      //   timeLTO = millis();
      // }
      timeRHS = millis(); // update current RHS time
      // RHS marks the end of single stance L
      // compute duration of left leg single stance phase
      // reject physiologically implausible durations before they corrupt
      // the estimate (mis-detected toe-off, spurious rest-time stance
      // change, or a doubled detection); keep the previous durSSL / estSSL
      // on rejection
      unsigned long durSSLcandidate = timeRHS - timeRTO;
      if (durSSLcandidate >= durSSMinValid
          && durSSLcandidate <= durSSMaxValid)
      {
        durSSL = durSSLcandidate;
        // estimate single stance duration using exponential updating factor
        estSSL = alpha * float(durSSL) + (1.0 - alpha) * estSSL;
      }
      // canStimL = true; // enable stimulation
    }
    break;

  case 2:    // right single stance
    if (LHS) // if left heel strike, enter double stance
    {
      phase = 4;
      // TODO: consider reimplementing if beneficial
      // if (RTO) {
      //   // if missed entire phase switch due to short double stance
      //   phase = 1;
      //   numStepsR++;
      //   timeRTO = millis();
      // }
      timeLHS = millis(); // update current LHS time
      // LHS marks the end of single stance R
      // compute duration of right leg single stance phase
      // reject physiologically implausible durations before they corrupt
      // the estimate (mis-detected toe-off, spurious rest-time stance
      // change, or a doubled detection); keep the previous durSSR / estSSR
      // on rejection
      unsigned long durSSRcandidate = timeLHS - timeLTO;
      if (durSSRcandidate >= durSSMinValid
          && durSSRcandidate <= durSSMaxValid)
      {
        durSSR = durSSRcandidate;
        // estimate single stance duration using exponential updating factor
        estSSR = alpha * float(durSSR) + (1.0 - alpha) * estSSR;
      }
      // canStimR = true; // enable stimulation
    }
    break;

  case 3:    // double stance after left single stance
    if (LTO) // if left toe off, enter right single stance
    {
      phase = 2;
      timeLTO = millis(); // update current LTO time
      numStepsL++;        // increment left step count
    }
    break;

  case 4:    // double stance after right single stance
    if (RTO) // if right toe off, enter left single stance
    {
      phase = 1;
      timeRTO = millis(); // update current RTO time
      numStepsR++;        // increment right step count
    }
    break;
  }
}

// -------------------------- Stimulation Triggering ------------------
// Fire the stim output when the estimated 50%-single-stance target
// delay has elapsed since the contralateral toe-off event. A gate that
// is still pending well past its target (pctSSLateTolerance) or whose
// expected single-stance onset never arrived (durGateMaxAgeFactor *
// estSS) is dropped -- echoed as a 'D' record -- rather than fired
// off-target or carried into a later stride. A dropped gate is a safe
// skipped stim.
void triggerStimulation()
{
  // TODO: move definition up to top
  unsigned long timeNow = millis();

  // expire a gate whose expected single-stance onset never arrived (e.g.
  // a missed contralateral toe-off); independent of phase so it catches
  // a stall regardless of what phase got stuck at. The bound scales with
  // the current single-stance estimate (see durGateMaxAgeFactor comment)
  // rather than a fixed ms value.
  unsigned long durGateMaxAgeL = (unsigned long)(durGateMaxAgeFactor * estSSL);
  unsigned long durGateMaxAgeR = (unsigned long)(durGateMaxAgeFactor * estSSR);
  if (shouldStimL && (timeNow - timeGateL) > durGateMaxAgeL)
  {
    shouldStimL = false;
    echoStimRecord('D', 'L', numStepsL, timeNow, timeRTO, estSSL);
  }
  if (shouldStimR && (timeNow - timeGateR) > durGateMaxAgeR)
  {
    shouldStimR = false;
    echoStimRecord('D', 'R', numStepsR, timeNow, timeLTO, estSSR);
  }

  // left leg stimulation trigger conditions
  // use contralateral leg (i.e., RHS - RTO) to determine L mid-single
  // stance
  // Use following conditions if troubleshooting:
  // canStimL
  // numStepsL % freqStim == 0
  if (phase == 1 && shouldStimL && !isStimmingL)
  {
    timeTargetStimL = (unsigned long)(percentSS2Stim * estSSL);
    unsigned long timeMaxStimL =
      (unsigned long)((percentSS2Stim + pctSSLateTolerance) * estSSL);
    unsigned long dtL = timeNow - timeRTO;

    if (dtL > timeMaxStimL) // past the acceptance window; drop, don't fire
    {
      shouldStimL = false;
      echoStimRecord('D', 'L', numStepsL, timeNow, timeRTO, estSSL);
    }
    else if (dtL >= timeTargetStimL)
    {
      digitalWrite(pinOutStimL, HIGH);
      digitalWrite(pinOutViconL, HIGH);
      // TODO: use 'timeNow' if temporally precise enough
      timeStimStartL = millis();
      isStimmingL  = true;
      // canStimL = false;
      shouldStimL = false; // reset trigger for next cycle
      echoStimRecord('S', 'L', numStepsL, timeStimStartL, timeRTO, estSSL);
    }
  }

  // right leg stimulation trigger conditions
  // use contralateral leg (i.e., LHS - LTO) to determine R mid-single
  // stance
  // Use following conditions if troubleshooting:
  // canStimR
  // numStepsR % freqStim == 0
  if (phase == 2 && shouldStimR && !isStimmingR)
  {
    timeTargetStimR = (unsigned long)(percentSS2Stim * estSSR);
    unsigned long timeMaxStimR =
      (unsigned long)((percentSS2Stim + pctSSLateTolerance) * estSSR);
    unsigned long dtR = timeNow - timeLTO;

    if (dtR > timeMaxStimR)
    {
      shouldStimR = false;
      echoStimRecord('D', 'R', numStepsR, timeNow, timeLTO, estSSR);
    }
    else if (dtR >= timeTargetStimR)
    {
      digitalWrite(pinOutStimR, HIGH);
      digitalWrite(pinOutViconR, HIGH);
      timeStimStartR = millis();
      isStimmingR  = true;
      // canStimR = false;
      shouldStimR = false; // reset trigger for next cycle
      echoStimRecord('S', 'R', numStepsR, timeStimStartR, timeLTO, estSSR);
    }
  }
}

// -------------------------- Stim Echo (Outbound) --------------------
// Echo one pulse or dropped-gate record to MATLAB as timing ground
// truth. This is an ADDITIVE OUTBOUND channel only: it does not touch
// the inbound 0/1/2/3 command protocol, the baud rate, the pins, or the
// trigger logic. Format (one newline-terminated CSV record):
//   <kind>,<leg>,<step>,<timeStimStart>,<timeTORef>,<estSS>
// where kind is 'S' for a delivered pulse or 'D' for a gate dropped by
// the lateness or gate-expiry guard in triggerStimulation(), leg is 'L'
// or 'R', step is the ipsilateral step counter, timeStimStart is the
// millis() time the pulse fired (or the drop was detected), timeTORef is
// the contralateral toe-off millis() reference used for the 50% target,
// and estSS is the current single-stance estimate (ms). The leading
// kind tag lets MATLAB tell these apart from any other serial output.
// For an 'S' record the pin already went HIGH before this call and the
// pulse is turned off by the time-based handleStimulationTimeout(), so
// the few hundred microseconds this print buffers into the UART FIFO do
// not affect pulse timing. MATLAB drains these non-blocking, off its
// control loop.
void echoStimRecord(char kind, char leg, int step,
                    unsigned long timeStimStart, unsigned long timeTORef,
                    float estSS)
{
  Serial.print(kind);
  Serial.print(",");
  Serial.print(leg);
  Serial.print(",");
  Serial.print(step);
  Serial.print(",");
  Serial.print(timeStimStart);
  Serial.print(",");
  Serial.print(timeTORef);
  Serial.print(",");
  Serial.println(estSS, 1); // 1 decimal place is ample for a ms estimate
}

// -------------------------- Stimulation Timeout ---------------------
// Turn off stim outputs once durStimPulse ms have elapsed.
void handleStimulationTimeout()
{
  unsigned long timeNow = millis();

  // left stimulation timeout
  if (isStimmingL && (timeNow - timeStimStartL) >= durStimPulse)
  {
    digitalWrite(pinOutStimL, LOW);
    digitalWrite(pinOutViconL, LOW);
    isStimmingL = false;
  }

  // right stimulation timeout
  if (isStimmingR && (timeNow - timeStimStartR) >= durStimPulse)
  {
    digitalWrite(pinOutStimR, LOW);
    digitalWrite(pinOutViconR, LOW);
    isStimmingR = false;
  }
}

// --- CSV Force Logging ----------------------------------------------
// Log raw left and right force readings as CSV over Serial at
// intervalLog ms intervals. Disabled in production: the call site in
// updateGaitEventStateMachine() is commented out (read
// HreflexStimArduino/README.md before enabling it).
void logForceData(int leftForce, int rightForce)
{
  unsigned long currentTime = millis();
  if (currentTime - timeLastLog >= intervalLog)
  {
    Serial.print(currentTime);
    Serial.print(",");
    Serial.print(leftForce);
    Serial.print(",");
    Serial.println(rightForce);
    timeLastLog = currentTime;
  }
}
