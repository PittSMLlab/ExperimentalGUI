function tests = testDetectStimArtifactOnline()
%TESTDETECTSTIMARTIFACTONLINE Tests for the causal detector.
%
%   Checks DETECTSTIMARTIFACTONLINE's streaming behavior (chunk-size
% independence, bounded finalization delay) and, as the load-bearing
% correctness test, that it agrees sample for sample with the offline
% HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER on identical synthetic data
% (GENERATESYNTHETICHREFLEXTRIAL). Also pins the polarity-agnostic
% localization rule both share, using a negative-dominant artifact
% fixture. Run with: runtests('testDetectStimArtifactOnline').
%
% Inputs:
%   None
%
% Outputs:
%   tests - test array produced by FUNCTIONTESTS
%
% Toolbox Dependencies:
%   None (external: labTools +Hreflex namespace)
%
% See also DETECTSTIMARTIFACTONLINE,
%   HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER,
%   GENERATESYNTHETICHREFLEXTRIAL.

tests = functiontests(localfunctions);

end

function testFinalizesExpectedNumberOfStimuli(testCase)
%TESTFINALIZESEXPECTEDNUMBEROFSTIMULI Stim count.
%
%   Every synthesized stimulus is eventually finalized exactly once, none
% dropped or duplicated.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None
%
% See also DETECTSTIMARTIFACTONLINE.

chunkSize = 17;   % samples per replayed chunk

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);
finalized = runOnlineDetectorChunked( ...
    trial.times, trial.trigR, trial.tapR, chunkSize);
verifyEqual(testCase, size(finalized, 1), 5);

end

function testChunkSizeInvarianceOfFinalizedIndices(testCase)
%TESTCHUNKSIZEINVARIANCEOFFINALIZEDINDICES Chunk size.
%
%   The finalized artifact indices must not depend on how the same signal is
% chunked, as a streaming re-implementation of a whole-trial algorithm
% requires.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None
%
% See also DETECTSTIMARTIFACTONLINE.

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);
finalizedSmallChunks = runOnlineDetectorChunked( ...
    trial.times, trial.trigR, trial.tapR, 1);
finalizedLargeChunks = runOnlineDetectorChunked( ...
    trial.times, trial.trigR, trial.tapR, 123);
verifyEqual(testCase, sortrows(finalizedSmallChunks), ...
    sortrows(finalizedLargeChunks));

end

function testNoFinalizationBeforeFullSearchWindowArrives(testCase)
%TESTNOFINALIZATIONBEFOREFULLSEARCHWINDOWARRIVES Onset stays pending.
%
%   A detected onset stays pending until winDurStim (default 100 ms) of
% future samples have arrived: the bounded, non-blocking delay
% DETECTSTIMARTIFACTONLINE documents.
%
% Inputs:
%   testCase - function-based test case
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None
%
% See also DETECTSTIMARTIFACTONLINE.

threshStimV = 2.5;    % V; the detector's default threshStim
partialWinS = 0.05;   % s after onset; before the 0.1 s window ends

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 1);
period = trial.period;
onsetSamp = find(trial.trigR > threshStimV, 1, 'first');

% feed only up to 50 ms after onset: not yet a full 100 ms window
cutoffInd = onsetSamp + round(partialWinS / period);
state = [];
[state, finalizedEarly] = hreflexMonitor.detectStimArtifactOnline( ...
    state, trial.times(1:cutoffInd), trial.trigR(1:cutoffInd), ...
    trial.tapR(1:cutoffInd));
verifyEqual(testCase, size(finalizedEarly, 1), 0);
verifyEqual(testCase, numel(state.pendingOnsetTimes), 1);

% now feed the rest: the full window has arrived, so it finalizes
[~, finalizedLater] = hreflexMonitor.detectStimArtifactOnline( ...
    state, trial.times(cutoffInd + 1:end), ...
    trial.trigR(cutoffInd + 1:end), trial.tapR(cutoffInd + 1:end));
verifyEqual(testCase, size(finalizedLater, 1), 1);

end

function testParityWithOfflineHelperRightLeg(testCase)
%TESTPARITYWITHOFFLINEHELPERRIGHTLEG Offline parity.
%
%   The online detector finds the same artifact sample indices as
% HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER run over the whole trial: the
% core parity guarantee for the re-implementation.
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
% See also DETECTSTIMARTIFACTONLINE,
%   HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER.

chunkSize = 13;   % samples per replayed chunk

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);

finalizedOnline = runOnlineDetectorChunked( ...
    trial.times, trial.trigR, trial.tapR, chunkSize);
indsOnline = sort(finalizedOnline(:, 2));

indsOffline = Hreflex.extractStimArtifactIndsFromTrigger( ...
    trial.times, {trial.tapR, []}, {trial.trigR, []});
indsOffline = sort(indsOffline{1});

verifyEqual(testCase, indsOnline, indsOffline);

end

function testParityWithOfflineHelperLeftLeg(testCase)
%TESTPARITYWITHOFFLINEHELPERLEFTLEG Offline parity.
%
%   Same parity guarantee as TESTPARITYWITHOFFLINEHELPERRIGHTLEG, on the
% left-leg cell slot to confirm the detector is leg-agnostic.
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
% See also DETECTSTIMARTIFACTONLINE,
%   HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER.

chunkSize = 13;   % samples per replayed chunk

trial = hreflexMonitor.generateSyntheticHreflexTrial('numStim', 5);

finalizedOnline = runOnlineDetectorChunked( ...
    trial.times, trial.trigL, trial.tapL, chunkSize);
indsOnline = sort(finalizedOnline(:, 2));

indsOffline = Hreflex.extractStimArtifactIndsFromTrigger( ...
    trial.times, {[], trial.tapL}, {[], trial.trigL});
indsOffline = sort(indsOffline{2});

verifyEqual(testCase, indsOnline, indsOffline);

end

function testLocalizesNegativeDominantArtifact(testCase)
%TESTLOCALIZESNEGATIVEDOMINANTARTIFACT Negative lobe wins.
%
%   The online detector and the offline helper must both land on the
% artifact's initial NEGATIVE deflection when it dominates a smaller
% positive rebound, even though neither lobe reaches 1 mV. Regression case:
% a signed-positive peak search with a 1 mV gate finds nothing here and
% falls back to the raw window maximum.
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
% See also BUILDNEGATIVEDOMINANTTRIAL,
%   HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER.

chunkSize = 29;   % samples per replayed chunk

trial = buildNegativeDominantTrial();

finalizedOnline = runOnlineDetectorChunked( ...
    trial.times, trial.trig, trial.tap, chunkSize);
verifyEqual(testCase, sort(finalizedOnline(:, 2)), trial.indsArtifact);

% the fixture's artifact is deliberately below the quality control
% floor, so the offline helper warns; that warning is asserted on by
% TESTFLAGSWEAKARTIFACTBELOWQUALITYFLOOR and only muted here
warnState = warning('off', 'Hreflex:weakStimArtifact');
indsOffline = Hreflex.extractStimArtifactIndsFromTrigger( ...
    trial.times, {trial.tap, []}, {trial.trig, []});
warning(warnState);
verifyEqual(testCase, sort(indsOffline{1}), trial.indsArtifact);

end

function testFlagsWeakArtifactBelowQualityFloor(testCase)
%TESTFLAGSWEAKARTIFACTBELOWQUALITYFLOOR QC floor.
%
%   The offline helper's minArtifactPeak is a quality control floor, not a
% detection gate: a stimulus below it is still localized but reported in
% isWeakArtifact, so a disabled stimulator or detached electrode is visible
% rather than silently analyzed.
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
% See also BUILDNEGATIVEDOMINANTTRIAL,
%   HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER.

trial = buildNegativeDominantTrial();
numStim = numel(trial.indsArtifact);

warnState = warning('off', 'Hreflex:weakStimArtifact');
[indsHighFloor, isWeakHighFloor] = ...
    Hreflex.extractStimArtifactIndsFromTrigger( ...
    trial.times, {trial.tap, []}, {trial.trig, []}, ...
    'minArtifactPeak', 1e-3);   % above the fixture's artifact
warning(warnState);
verifyEqual(testCase, numel(indsHighFloor{1}), numStim);
verifyTrue(testCase, all(isWeakHighFloor{1}));

[~, isWeakLowFloor] = Hreflex.extractStimArtifactIndsFromTrigger( ...
    trial.times, {trial.tap, []}, {trial.trig, []}, ...
    'minArtifactPeak', 1e-4);   % below the fixture's artifact
verifyFalse(testCase, any(isWeakLowFloor{1}));

end

%% Local Functions

function trial = buildNegativeDominantTrial()
%BUILDNEGATIVEDOMINANTTRIAL Synthetic weak artifact.
%
%   Each stimulus produces a downward deflection followed 1.5 ms later
% by a smaller positive rebound -- the shape measured on real
% SpinalAdapt proximal TA data -- placed 50 ms after the trigger rising
% edge to mirror the Delsys wireless transmission delay.
%
% Inputs:
%   None
%
% Outputs:
%   trial - struct with fields times, trig, tap (numSamples x 1) and
%           indsArtifact (numStim x 1 ground-truth artifact indices,
%           ascending)
%
% Toolbox Dependencies:
%   None
%
% See also TESTLOCALIZESNEGATIVEDOMINANTARTIFACT.

period  = 0.0005;   % 2 kHz, matches labTools' +Hreflex assumption
times   = (0:period:3.0)';
numStim = 4;
onsetTimes = 0.5 + (0:numStim - 1)' * 0.6;  % s; well separated

pulseDur      = 0.02;    % s; trigger pulse duration
trigHighV     = 5;       % V; trigger pulse level
noiseStdV     = 2e-5;    % V; background EMG noise
artifactDelay = 0.050;   % s; ~Delsys wireless transmission delay
reboundDelay  = 0.0015;  % s; measured artifact trough-to-peak spacing
ampNeg        = 6e-4;    % V; initial downward deflection
ampPos        = 3e-4;    % V; smaller positive rebound
% NOTE: both lobes sit below the 1e-3 V default minArtifactPeak, so a
% peak-height-gated search finds nothing to lock onto

rng(7);   % reproducible synthetic noise across test runs
trig = zeros(size(times));
tap  = noiseStdV * randn(size(times));
indsArtifact = nan(numStim, 1);

for st = 1:numStim
    onset = onsetTimes(st);
    trig(times >= onset & times < onset + pulseDur) = trigHighV;
    [~, indNeg] = min(abs(times - (onset + artifactDelay)));
    indPos = indNeg + round(reboundDelay / period);
    tap(indNeg) = tap(indNeg) - ampNeg;
    tap(indPos) = tap(indPos) + ampPos;
    indsArtifact(st) = indNeg;
end

trial.times        = times;
trial.trig         = trig;
trial.tap          = tap;
trial.indsArtifact = indsArtifact;

end

function finalized = runOnlineDetectorChunked(times, trig, tap, chunkSize)
%RUNONLINEDETECTORCHUNKED Replay in fixed chunks.
%
%   Replays a full signal through DETECTSTIMARTIFACTONLINE and collects
% every finalized detection.
%
% Inputs:
%   times, trig, tap - numSamples x 1 arrays (see
%                       DETECTSTIMARTIFACTONLINE)
%   chunkSize        - samples per simulated streaming chunk
%
% Outputs:
%   finalized - numStim x 2 array, columns [onsetTime artifactInd],
%               accumulated across all chunks
%
% Toolbox Dependencies:
%   None
%
% See also DETECTSTIMARTIFACTONLINE.

state = [];
finalized = zeros(0, 2);
numSamps = numel(times);
for startInd = 1:chunkSize:numSamps
    endInd = min(startInd + chunkSize - 1, numSamps);
    [state, newFinalized] = hreflexMonitor.detectStimArtifactOnline( ...
        state, times(startInd:endInd), trig(startInd:endInd), ...
        tap(startInd:endInd));
    finalized = [finalized; newFinalized]; %#ok<AGROW>
end

end
