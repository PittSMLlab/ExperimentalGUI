function tests = testHreflexMwaveMonitorReplay()
%TESTHREFLEXMWAVEMONITORREPLAY Online vs offline parity.
%
%   Replays a trial through STEPHREFLEXMONITOR in chunks, as streamed
% live, and compares the M-/H-wave/noise amplitudes with the offline
% pipeline (HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER,
% HREFLEX.EXTRACTSNIPPETS, HREFLEX.COMPUTEAMPLITUDES) run once over the
% whole trial. This is the monitor's primary correctness guarantee:
% COMPUTEAMPLITUDES' outlier-duration correction is a population
% statistic, so evaluating amplitudes per stimulus instead of over the
% growing snippet set would break parity (see BUILDOUTLIERTRIAL).
%
%   Runs hardware-free against a synthetic fixture. A lab-only test also
% replays a real calibration C3D when one is configured
% (TESTREPLAYAGAINSTREALCALIBRATIONC3D) and is skipped, not failed,
% otherwise. Run with: runtests('testHreflexMwaveMonitorReplay').
%
% Inputs:
%   None
%
% Outputs:
%   tests - test array produced by FUNCTIONTESTS
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace; the lab-only test also
%   needs BTK, see HREFLEXSOURCEREPLAYC3D)
%
% See also STEPHREFLEXMONITOR, DETECTSTIMARTIFACTONLINE,
%   HREFLEXSOURCEREPLAYC3D, GENERATESYNTHETICHREFLEXTRIAL,
%   HREFLEX.EXTRACTSNIPPETS, HREFLEX.COMPUTEAMPLITUDES.

tests = functiontests(localfunctions);

end

function testAmplitudeParityWithOfflinePipelineRightLeg(testCase)
%TESTAMPLITUDEPARITYWITHOFFLINEPIPELINERIGHTLEG Parity.
%
%   Chunked online amplitudes match the offline pipeline on the right-leg
% cell slot.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also STEPHREFLEXMONITOR, COMPUTEOFFLINEAMPS.

chunkSize = 17;     % samples per replayed chunk
absTol    = 1e-9;   % mV; online vs offline round-off allowance

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);
[amps, numStim] = replayTrialLeg(trial, 1, chunkSize);
verifyEqual(testCase, numStim, 5);

ampsOffline = computeOfflineAmps(trial, 1);
verifyEqual(testCase, amps, ampsOffline, 'AbsTol', absTol);

end

function testGrowingSetOutlierCorrectionMattersRightLeg(testCase)
%TESTGROWINGSETOUTLIERCORRECTIONMATTERSRIGHTLEG Recompute.
%
%   Shows that STEPHREFLEXMONITOR's growing-set recompute is load-bearing.
% BUILDOUTLIERTRIAL makes one stimulus actually trigger
% HREFLEX.COMPUTEAMPLITUDES' population-level outlier-duration correction:
% the growing-set result must match the offline batch result, while a
% per-stimulus (N = 1) computation, where ISOUTLIER can never fire, must
% not.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also STEPHREFLEXMONITOR, BUILDOUTLIERTRIAL, HREFLEX.COMPUTEAMPLITUDES.

chunkSize = 17;     % samples per replayed chunk
absTol    = 1e-9;   % mV; online vs offline round-off allowance
mvPerV    = 1000;   % V to mV

trial = buildOutlierTrial();

% confirm the crafted signal actually engages the outlier correction --
% otherwise this test would not exercise the regression it targets
[ampsOffline, usedMedMinMaxInds] = computeOfflineAmps(trial, 1);
verifyTrue(testCase, usedMedMinMaxInds{1, 1}(5));

% growing-set (correct) computation, via STEPHREFLEXMONITOR
[ampsGrowing, ~] = replayTrialLeg(trial, 1, chunkSize);
verifyEqual(testCase, ampsGrowing, ampsOffline, 'AbsTol', absTol);

% a (wrong) per-stimulus computation: HREFLEX.COMPUTEAMPLITUDES called
% on each snippet alone (N=1), where the outlier correction can never
% engage -- must disagree with the growing-set result for stim 5
indsOffline = Hreflex.extractStimArtifactIndsFromTrigger( ...
    trial.times, {trial.tapR, []}, {trial.trigR, []});
snippetsAll = Hreflex.extractSnippets({indsOffline{1};[]}, ...
    {trial.hR;[]});
snippetsAll = snippetsAll{1, 1};
ampsPerStim5Cell = Hreflex.computeAmplitudes( ...
    {snippetsAll(5, :);[]});
ampsPerStim5 = mvPerV * ampsPerStim5Cell{1, 1};

verifyNotEqual(testCase, ampsGrowing(5, 1), ampsPerStim5);

end

function testMwaveMarkerIndsMatchDisplayedAmplitude(testCase)
%TESTMWAVEMARKERINDSMATCHDISPLAYEDAMPLITUDE Markers.
%
%   STEPHREFLEXMONITOR's mWaveInds, which UPDATEMONITORFIGURE plots, must
% index the peak and trough of the displayed (possibly outlier-corrected)
% M-wave amplitude, for every stimulus of BUILDOUTLIERTRIAL.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also STEPHREFLEXMONITOR, UPDATEMONITORFIGURE.

chunkSize = 17;     % samples per replayed chunk
absTol    = 1e-9;   % mV; online vs offline round-off allowance
mvPerV    = 1000;   % V to mV

trial = buildOutlierTrial();
[amps, numStim, mWaveInds, snippets] = replayTrialLeg(trial, 1, chunkSize);
verifyEqual(testCase, numStim, 5);

for st = 1:numStim
    markerAmpMv = mvPerV * abs(snippets(st, mWaveInds(st, 2)) - ...
        snippets(st, mWaveInds(st, 1)));
    verifyEqual(testCase, markerAmpMv, amps(st, 1), 'AbsTol', absTol);
end

end

function testAmplitudeParityWithOfflinePipelineLeftLeg(testCase)
%TESTAMPLITUDEPARITYWITHOFFLINEPIPELINELEFTLEG Parity.
%
%   Same parity guarantee as TESTAMPLITUDEPARITYWITHOFFLINEPIPELINERIGHTLEG,
% on the left-leg cell slot.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also STEPHREFLEXMONITOR, COMPUTEOFFLINEAMPS.

chunkSize = 17;     % samples per replayed chunk
absTol    = 1e-9;   % mV; online vs offline round-off allowance

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);
[amps, numStim] = replayTrialLeg(trial, 2, chunkSize);
verifyEqual(testCase, numStim, 5);

ampsOffline = computeOfflineAmps(trial, 2);
verifyEqual(testCase, amps, ampsOffline, 'AbsTol', absTol);

end

function testPeriodicTrimDoesNotChangeAmplitudes(testCase)
%TESTPERIODICTRIMDOESNOTCHANGEAMPLITUDES Trimming.
%
%   Trimming raw buffers during a run, as the live loop does, must not
% change any result, and must actually shrink the buffers.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also TRIMMONITORBUFFERS, STEPHREFLEXMONITOR.

chunkSize = 20;   % samples; one 100 Hz frame at 2 kHz

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);
[amps, numStim] = replayTrialLeg(trial, 1, chunkSize);

keepS = 0.3;    % s; far shorter than the trial, so trims really happen
state = [];
numSamps = numel(trial.trigR);
numChunks = 0;
for startInd = 1:chunkSize:numSamps
    endInd = min(startInd + chunkSize - 1, numSamps);
    chunk.times = trial.times(startInd:endInd);
    chunk.trig  = trial.trigR(startInd:endInd);
    chunk.tap   = trial.tapR(startInd:endInd);
    chunk.h     = trial.hR(startInd:endInd);
    state = hreflexMonitor.stepHreflexMonitor( ...
        state, chunk, trial.muscle, 1);
    numChunks = numChunks + 1;
    if mod(numChunks, 5) == 0
        state = hreflexMonitor.trimMonitorBuffers(state, 'keepS', keepS);
    end
end

verifyEqual(testCase, size(state.amps, 1), numStim);
verifyEqual(testCase, state.amps, amps, 'AbsTol', 1e-12);
verifyLessThan(testCase, numel(state.hBuf), numSamps / 2);
verifyEqual(testCase, numel(state.hBuf), numel(state.detect.tap));

end

function testLostSnippetSamplesInvalidateOnlyThatStimulus(testCase)
%TESTLOSTSNIPPETSAMPLESINVALIDATEONLYTHATSTIMULUS Lost data.
%
%   NaN inside one stimulus's H-muscle snippet excludes that stimulus, keeps
% the other four, and leaves no NaN amplitudes.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also STEPHREFLEXMONITOR.

chunkSize    = 20;      % samples; one 100 Hz frame at 2 kHz
onsetAbsTolS = 0.002;   % s; allowed onset time difference

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);
onset = trial.onsetTimesR(2);
isLost = trial.times >= onset + 0.010 & trial.times < onset + 0.020;
trial.hR(isLost) = NaN;
[amps, numStim, ~, ~, invalidOnsets] = replayTrialLeg(trial, 1, chunkSize);

verifyEqual(testCase, numStim, 4);
verifyEqual(testCase, numel(invalidOnsets), 1);
verifyEqual(testCase, invalidOnsets, onset, 'AbsTol', onsetAbsTolS);
verifyFalse(testCase, any(isnan(amps(:))));

end

function testLostTaWindowSamplesInvalidateTheStimulus(testCase)
%TESTLOSTTAWINDOWSAMPLESINVALIDATETHESTIMULUS Lost TA data.
%
%   NaN in the TA search window excludes the stimulus even when its H-muscle
% snippet is complete, since the true artifact could be what was lost.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also STEPHREFLEXMONITOR, DETECTSTIMARTIFACTONLINE.

chunkSize    = 20;      % samples; one 100 Hz frame at 2 kHz
onsetAbsTolS = 0.002;   % s; allowed onset time difference

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);
onset = trial.onsetTimesR(3);
isLost = trial.times >= onset - 0.060 & trial.times < onset - 0.050;
trial.tapR(isLost) = NaN;
[~, numStim, ~, ~, invalidOnsets] = replayTrialLeg(trial, 1, chunkSize);

verifyEqual(testCase, numStim, 4);
verifyEqual(testCase, invalidOnsets, onset, 'AbsTol', onsetAbsTolS);

end

function testReplayAgainstRealCalibrationC3D(testCase)
%TESTREPLAYAGAINSTREALCALIBRATIONC3D Real lab trial.
%
%   Replays a real prior SpinalAdapt H-reflex calibration C3D and confirms
% the online pipeline's stimulus count and M-wave amplitudes match the
% offline pipeline. Skipped (not failed) unless the HREFLEX_REPLAY_TEST_C3D
% environment variable names a calibration trial's C3D file.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace; BTK)
%
% See also HREFLEXSOURCEREPLAYC3D, STEPHREFLEXMONITOR.

chunkSize = 20;   % samples; one 100 Hz frame at 2 kHz

c3dPath = getenv('HREFLEX_REPLAY_TEST_C3D');
testCase.assumeTrue(~isempty(c3dPath) && isfile(c3dPath), ...
    ['Set the HREFLEX_REPLAY_TEST_C3D environment variable to a ' ...
    'real calibration trial C3D path to run this lab-only test; ' ...
    'skipping (not failing) since none is configured.']);

trial = hreflexMonitor.hreflexSourceReplayC3D(c3dPath, 'muscle', 'SOL');
% chunk size matches the ~20 subsamples/frame the probe checks for
[amps, ~] = replayTrialLeg(trial, 1, chunkSize);
ampsOffline = computeOfflineAmps(trial, 1);

verifyEqual(testCase, size(amps, 1), size(ampsOffline, 1));
verifyEqual(testCase, amps, ampsOffline, 'AbsTol', 1e-6);

end

%% Local Functions

function trial = buildOutlierTrial()
%BUILDOUTLIERTRIAL Trial with one outlier duration.
%
%   A synthetic 5-stimulus trial whose H-muscle signal is hand-crafted from
% single-sample peak/trough pairs, so each M-wave peak-to-trough duration is
% known exactly rather than left to window truncation or noise. The last
% duration is deliberately an outlier, engaging HREFLEX.COMPUTEAMPLITUDES'
% population-level outlier-duration correction.
%
% Inputs:
%   None
%
% Outputs:
%   trial - struct from GENERATESYNTHETICHREFLEXTRIAL with hR replaced
%
% Toolbox Dependencies:
%   None
%
% See also GENERATESYNTHETICHREFLEXTRIAL, HREFLEX.COMPUTEAMPLITUDES.

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);

period = trial.period;
troughOffsetS = 0.010;   % s after onset; lands inside the M-wave
% window once aligned to the (onset + 3 ms TAP artifact delay) snippet
% t=0, for every duration below
durationsSamples = [6 6 6 6 24];   % last stim deliberately an outlier
peakAmp   = 0.01;   % V; far above the background noise
noiseStdV = 1e-4;   % V; background EMG noise
hR = noiseStdV * randn(size(trial.times));
for st = 1:5
    troughTime = trial.onsetTimesR(st) + troughOffsetS;
    peakTime   = troughTime + durationsSamples(st) * period;
    troughInd  = round(troughTime / period) + 1;
    peakInd    = round(peakTime / period) + 1;
    hR(troughInd) = hR(troughInd) - peakAmp;
    hR(peakInd)   = hR(peakInd) + peakAmp;
end
trial.hR = hR;

end

function [amps, numStim, mWaveInds, snippets, invalidOnsets] = ...
    replayTrialLeg( ...
    trial, legSlot, chunkSize)
%REPLAYTRIALLEG Replay one leg in fixed-size chunks.
%
%   Runs one leg of TRIAL through STEPHREFLEXMONITOR, simulating streaming
% cadence, and returns the final accumulated results.
%
% Inputs:
%   trial     - struct from HREFLEXSOURCEREPLAYC3D or
%               GENERATESYNTHETICHREFLEXTRIAL
%   legSlot   - 1 = right leg, 2 = left leg
%   chunkSize - samples per simulated streaming chunk
%
% Outputs:
%   amps      - numStim x 3 array (M-wave, H-wave, noise, mV)
%   numStim   - number of stimuli finalized
%   mWaveInds - numStim x 2 array; see STEPHREFLEXMONITOR's state.
%               mWaveInds
%   snippets  - numStim x 121 array; see STEPHREFLEXMONITOR's state.
%               snippets
%   invalidOnsets - numInvalid x 1 array; see STEPHREFLEXMONITOR's
%               state.invalidOnsetTimes
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also STEPHREFLEXMONITOR.

if legSlot == 1
    trigAll = trial.trigR;  tapAll = trial.tapR;  hAll = trial.hR;
else
    trigAll = trial.trigL;  tapAll = trial.tapL;  hAll = trial.hL;
end

state = [];
numSamps = numel(trigAll);
for startInd = 1:chunkSize:numSamps
    endInd = min(startInd + chunkSize - 1, numSamps);
    chunk.times = trial.times(startInd:endInd);
    chunk.trig  = trigAll(startInd:endInd);
    chunk.tap   = tapAll(startInd:endInd);
    chunk.h     = hAll(startInd:endInd);
    state = hreflexMonitor.stepHreflexMonitor( ...
        state, chunk, trial.muscle, legSlot);
end

amps = state.amps;
numStim = size(amps, 1);
mWaveInds = state.mWaveInds;
snippets = state.snippets;
invalidOnsets = state.invalidOnsetTimes;

end

function [ampsOffline, usedMedMinMaxInds] = computeOfflineAmps( ...
    trial, legSlot)
%COMPUTEOFFLINEAMPS Whole-trial offline amplitudes.
%
%   Runs one leg through HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER,
% HREFLEX.EXTRACTSNIPPETS, and HREFLEX.COMPUTEAMPLITUDES.
%
%   NOTE: unlike GENERATEHREFLEXRECRUITMENTCURVES, this does not route
% EMG through labTimeSeries (which zero-value-substitutes NaN); this
% monitor's online pipeline does not do that substitution either, so
% the two sides stay consistent with each other for this parity
% check (a possible source of a small discrepancy if ever diffed
% against that script's own saved output on real data).
%
% Inputs:
%   trial   - struct from HREFLEXSOURCEREPLAYC3D or
%             GENERATESYNTHETICHREFLEXTRIAL
%   legSlot - 1 = right leg, 2 = left leg
%
% Outputs:
%   ampsOffline       - numStim x 3 array (M-wave, H-wave, noise, mV)
%   usedMedMinMaxInds - HREFLEX.COMPUTEAMPLITUDES' 2 x 2 cell of
%                       outlier-duration correction flags (see its
%                       header); returned as-is for tests that need to
%                       confirm the correction actually engaged
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also HREFLEX.COMPUTEAMPLITUDES.

mvPerV = 1000;   % V to mV

emptyCell = {[]; []};
trigCell = emptyCell;  tapCell = emptyCell;  hCell = emptyCell;
if legSlot == 1
    trigCell{1} = trial.trigR;  tapCell{1} = trial.tapR;
    hCell{1}    = trial.hR;
else
    trigCell{2} = trial.trigL;  tapCell{2} = trial.tapL;
    hCell{2}    = trial.hL;
end

indsOffline = Hreflex.extractStimArtifactIndsFromTrigger( ...
    trial.times, tapCell, trigCell);
indsPeaks = emptyCell;
indsPeaks{legSlot} = indsOffline{legSlot};

snippets = Hreflex.extractSnippets(indsPeaks, hCell);
ampsCell = emptyCell;
ampsCell{legSlot} = snippets{legSlot, 1};
[amps, ~, usedMedMinMaxInds] = Hreflex.computeAmplitudes(ampsCell);
ampsOffline = mvPerV * [amps{legSlot, 1} amps{legSlot, 2} amps{legSlot, 3}];

end
