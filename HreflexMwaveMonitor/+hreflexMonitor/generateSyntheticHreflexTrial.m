function trial = generateSyntheticHreflexTrial(options)
%GENERATESYNTHETICHREFLEXTRIAL Build a synthetic H-reflex trial fixture.
%
%   Produces a TRIAL struct in the shape HREFLEXSOURCEREPLAYC3D returns
% (period, times, trigR/L, tapR/L, hR/L, muscle), plus ground-truth onset
% times, without BTK or a real C3D file, so the online-vs-offline parity
% tests run without lab hardware or server access.
%
%   The 3rd stimulus on each leg has a wider M-wave bump, for waveform
% variability. NOTE: this does NOT reliably engage
% HREFLEX.COMPUTEAMPLITUDES' population-level outlier-duration correction
% (window truncation and noise dominate the peak/trough placement), so
% TESTHREFLEXMWAVEMONITORREPLAY hand-crafts a separate signal for that.
%
% Inputs:
%   None
%
% Optional Name-Value Inputs:
%   numStim  - stimuli per leg (default: 5)
%   duration - trial duration, s (default: 3.0)
%
% Outputs:
%   trial - struct; see HREFLEXSOURCEREPLAYC3D for field definitions,
%           plus onsetTimesR/onsetTimesL (ground-truth onset times, s)
%
% Toolbox Dependencies:
%   None
%
% See also HREFLEXSOURCEREPLAYC3D, TESTDETECTSTIMARTIFACTONLINE,
%   TESTHREFLEXMWAVEMONITORREPLAY.

arguments
    options.numStim  (1,1) double {mustBePositive, mustBeInteger} = 5
    options.duration (1,1) double {mustBePositive} = 3.0
end

period = 0.0005;   % 2 kHz, matches labTools' +Hreflex assumption
times  = (0:period:options.duration)';

firstOnsetR = 0.5;   % s; first right-leg stimulus
firstOnsetL = 0.6;   % s; first left-leg, offset from the right

rng(42);   % reproducible synthetic noise across test runs
[trigR, tapR, hR, onsetTimesR] = buildLegSignal( ...
    times, options.numStim, firstOnsetR);
[trigL, tapL, hL, onsetTimesL] = buildLegSignal( ...
    times, options.numStim, firstOnsetL);

trial.period      = period;
trial.times       = times;
trial.trigR       = trigR;
trial.trigL       = trigL;
trial.tapR        = tapR;
trial.tapL        = tapL;
trial.hR          = hR;
trial.hL          = hL;
trial.muscle      = 'SOL';
trial.onsetTimesR = onsetTimesR;
trial.onsetTimesL = onsetTimesL;

end

%% Local Functions

function [trig, tap, hMuscle, onsetTimes] = buildLegSignal( ...
    times, numStim, firstOnset)
%BUILDLEGSIGNAL Synthesize one leg's trigger, TAP, and H-muscle signal.
%
% Inputs:
%   times      - numSamples x 1 array of sample times (s)
%   numStim    - number of stimuli to synthesize
%   firstOnset - onset time of the first stimulus (s)
%
% Outputs:
%   trig       - numSamples x 1 stimulator trigger signal (V)
%   tap        - numSamples x 1 proximal TA EMG signal (V)
%   hMuscle    - numSamples x 1 H-reflex muscle EMG signal (V)
%   onsetTimes - numStim x 1 ground-truth stim onset times (s)
%
% Toolbox Dependencies:
%   None
%
% See also DGAUSSBUMP.

stimSpacing = 0.5;   % s between stimuli
onsetTimes  = firstOnset + (0:numStim - 1)' * stimSpacing;

pulseDur      = 0.02;      % s; trigger pulse duration
artifactDelay = 0.003;     % s; onset -> TAP artifact peak
artifactWidth = 0.002;     % s; TAP artifact bump half-width
mWaveDelay    = 0.010;     % s; onset -> M-wave bump center (within
% HREFLEX.COMPUTEAMPLITUDES' 4.5-20 ms M-wave window)
mWaveWidthNormal = 0.0015; % s; typical M-wave bump half-width
mWaveWidthWide   = 0.004;  % s; deliberately wider (3rd stim; see header)
hWaveDelay = 0.035;        % s; onset -> H-wave bump center (within the
% 25-45 ms H-wave window)
hWaveWidth = 0.002;        % s; H-wave bump half-width

trigHighV    = 5;      % V; trigger pulse level, above the 2.5 V threshold
noiseStdV    = 1e-4;   % V; background EMG noise
artifactAmpV = 0.01;   % V; TAP artifact bump amplitude scale
mWaveAmpV    = 5e-4;   % V; M-wave bump amplitude scale
hWaveAmpV    = 3e-4;   % V; H-wave bump amplitude scale
wideStimNum  = 3;      % stimulus given the wide M-wave

trig    = zeros(size(times));
tap     = noiseStdV * randn(size(times));
hMuscle = noiseStdV * randn(size(times));

for st = 1:numStim
    onset = onsetTimes(st);
    trig(times >= onset & times < onset + pulseDur) = trigHighV;
    tap = tap + dGaussBump(times, onset + artifactDelay, ...
        artifactWidth, artifactAmpV);

    if st == wideStimNum   % deliberately wide M-wave; see header note
        mWaveWidth = mWaveWidthWide;
    else
        mWaveWidth = mWaveWidthNormal;
    end
    hMuscle = hMuscle + dGaussBump(times, onset + mWaveDelay, ...
        mWaveWidth, mWaveAmpV);
    hMuscle = hMuscle + dGaussBump(times, onset + hWaveDelay, ...
        hWaveWidth, hWaveAmpV);
end

end

function bump = dGaussBump(times, center, halfWidth, amp)
%DGAUSSBUMP Biphasic (derivative-of-Gaussian) synthetic EMG bump.
%
%   A smooth, deterministic peak-then-trough (or vice versa) shape
% centered at CENTER, used to synthesize artifact/M-wave/H-wave-like
% deflections with a clean peak-to-peak amplitude.
%
% Inputs:
%   times     - numSamples x 1 array of sample times (s)
%   center    - bump center time (s)
%   halfWidth - bump half-width (s)
%   amp       - bump amplitude scale (V)
%
% Outputs:
%   bump - numSamples x 1 array
%
% Toolbox Dependencies:
%   None
%
% See also BUILDLEGSIGNAL.

bump = amp * ((times - center) / halfWidth) .* ...
    exp(-((times - center).^2) / (2 * halfWidth^2));

end
