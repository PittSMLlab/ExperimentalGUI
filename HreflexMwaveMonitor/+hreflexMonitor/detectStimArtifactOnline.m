function [state, finalized, hasGapInWindow] = detectStimArtifactOnline( ...
    state, ...
    chunkTimes, chunkTrig, chunkTAP, options)
%DETECTSTIMARTIFACTONLINE Causal H-reflex stim artifact detector.
%
%   Causal re-implementation of the two private subfunctions of labTools'
% HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER (getStimOnsetTimes,
% findStimArtifactInds): detects the rising edge of the stimulation
% trigger pulse, then locates the artifact peak in the proximal TA EMG as
% the largest ABSOLUTE deflection from the search window median (polarity
% agnostic, since the artifact is commonly negative-dominant). An onset is
% finalized only once the whole +-winDurStim window has arrived, a bounded
% delay (default 100 ms) rather than a blocking wait. The offline helper
% is whole-trial, so TESTDETECTSTIMARTIFACTONLINE checks that the two
% agree sample for sample.
%
% Inputs:
%   state      - running detector state; pass [] on the first call to
%                initialize. Struct fields: times, trig, tap (growing
%                buffers of everything seen so far), wasAboveThresh
%                (logical; trigger state at the end of the previous
%                chunk), pendingOnsetTimes (onsets awaiting enough
%                future samples to finalize), period (s; cached from
%                the first two samples)
%   chunkTimes - numSamples x 1 array of new sample times (s), relative
%                to trial start, contiguous with any previous chunk
%   chunkTrig  - numSamples x 1 array of new stimulation trigger
%                samples (V)
%   chunkTAP   - numSamples x 1 array of new proximal TA EMG samples
%                (V)
%
% Optional Name-Value Inputs:
%   threshStim      - stim trigger pulse detection threshold, V
%                     (default: 2.5, matches HREFLEX.
%                     EXTRACTSTIMARTIFACTINDSFROMTRIGGER)
%   winDurStim      - search window duration around trigger pulse, s
%                     (default: 0.1, matches the offline helper). NOTE:
%                     wide enough to span the ~50 ms Delsys wireless
%                     EMG transmission delay.
%
% Outputs:
%   state     - updated running state to pass into the next call
%   finalized - numNewlyFinalized x 2 array, columns [onsetTime
%               artifactInd]; artifactInd indexes into
%               state.times/state.tap (the full buffer seen so far).
%               0x2 if none finalized this call.
%   hasGapInWindow - numNewlyFinalized x 1 logical; true where the TA
%               search window contained NaN samples (lost frames), so
%               the true artifact may be the part that was lost and
%               artifactInd cannot be trusted. Always false in replay.
%
% Toolbox Dependencies:
%   None
%
% See also HREFLEX.EXTRACTSTIMARTIFACTINDSFROMTRIGGER, STEPHREFLEXMONITOR,
%   TESTDETECTSTIMARTIFACTONLINE.

arguments
    state
    chunkTimes (:,1) double
    chunkTrig  (:,1) double
    chunkTAP   (:,1) double
    options.threshStim (1,1) double {mustBePositive} = 2.5
    options.winDurStim (1,1) double {mustBePositive} = 0.1
end

if isempty(state)  % first call: initialize the running detector state
    state = struct( ...
        'times', zeros(0, 1), ...
        'trig', zeros(0, 1), ...
        'tap', zeros(0, 1), ...
        'wasAboveThresh', false, ...
        'pendingOnsetTimes', zeros(0, 1), ...
        'period', NaN);
end

finalized = zeros(0, 2);   % [onsetTime artifactInd]; none yet this call
hasGapInWindow = false(0, 1);
if isempty(chunkTimes)
    return;
end

%% Detect New Rising Edges (Causal Equivalent of GETSTIMONSETTIMES)
% rising edge: a sample above threshStim after one at or below it;
% wasAboveThresh carries that across chunks (the offline helper's
% diff([0; indsStimAll]) > 1, whose leading 0 is the initial false)
aboveNew  = chunkTrig > options.threshStim;
prevAbove = [state.wasAboveThresh; aboveNew(1:end-1)];
isEdge    = aboveNew & ~prevAbove;
state.wasAboveThresh = aboveNew(end);

%% Append the New Chunk to the Running Buffers
state.times = [state.times; chunkTimes];
state.trig  = [state.trig;  chunkTrig];
state.tap   = [state.tap;   chunkTAP];
if isnan(state.period) && numel(state.times) >= 2
    state.period = state.times(2) - state.times(1);
end
state.pendingOnsetTimes = [state.pendingOnsetTimes; chunkTimes(isEdge)];

%% Finalize Any Onsets With a Full Search Window Now Available
if isempty(state.pendingOnsetTimes) || isnan(state.period)
    return;
end

winSamples = round(options.winDurStim / state.period);
isResolved = false(numel(state.pendingOnsetTimes), 1);
for pp = 1:numel(state.pendingOnsetTimes)
    onsetTime = state.pendingOnsetTimes(pp);
    [~, indStim] = min(abs(state.times - onsetTime));
    if numel(state.times) < indStim + winSamples
        continue;   % not enough future samples yet; retry next call
    end
    isResolved(pp) = true;

    winSearch = max(1, indStim - winSamples): ...
        min(numel(state.tap), indStim + winSamples);
    % same rule as the offline findStimArtifactInds; no peak-height
    % threshold, since the trigger pulse already anchors the window
    segment = state.tap(winSearch);
    deflection = abs(segment - median(segment, 'omitnan'));
    [~, indPeak] = max(deflection, [], 'omitnan');
    finalized(end+1, :) = [onsetTime winSearch(indPeak)]; %#ok<AGROW>
    hasGapInWindow(end+1, 1) = any(isnan(segment)); %#ok<AGROW>
end
state.pendingOnsetTimes(isResolved) = [];

end
