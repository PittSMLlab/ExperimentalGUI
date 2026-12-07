function tests = testAssembleLiveChunk()
%TESTASSEMBLELIVECHUNK Unit tests for live frame-to-chunk assembly.
%
%   Run with: runtests('testAssembleLiveChunk'). Needs no Vicon or BTK.
%
% Inputs:
%   None
%
% Outputs:
%   tests - test array produced by FUNCTIONTESTS
%
% Toolbox Dependencies:
%   None
%
% See also ASSEMBLELIVECHUNK.

tests = functiontests(localfunctions);

end

function testConsecutiveFramesAreContiguous(testCase)
%TESTCONSECUTIVEFRAMESARECONTIGUOUS No gap, no padding.
%
%   Times continue across consecutive frames, with no padding and no lost
% frames counted.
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
% See also ASSEMBLELIVECHUNK.

period  = 0.0005;   % s; 2 kHz EMG sample period
numEmg  = 20;       % EMG subsamples per 100 Hz frame
numTrig = 10;       % trigger subsamples per frame
absTol  = 1e-12;    % s; round-off allowance on sample times

[srcState, chunk1] = hreflexMonitor.assembleLiveChunk([], 100, ...
    ones(numEmg, 1), 2 * ones(numEmg, 1), 3 * ones(numTrig, 1), period);
[srcState, chunk2] = hreflexMonitor.assembleLiveChunk(srcState, 101, ...
    ones(numEmg, 1), 2 * ones(numEmg, 1), 3 * ones(numTrig, 1), period);

verifyEqual(testCase, numel(chunk1.times), numEmg);
verifyEqual(testCase, chunk1.times(1), 0, 'AbsTol', absTol);
verifyEqual(testCase, chunk2.times(1), numEmg * period, 'AbsTol', absTol);
verifyEqual(testCase, srcState.numLostFrames, 0);
verifyFalse(testCase, any(isnan(chunk2.tap)));

end

function testLostFramesArePaddedWithNaN(testCase)
%TESTLOSTFRAMESAREPADDEDWITHNAN Gaps become NaN.
%
%   Skipped frame numbers become NaN samples, so later samples keep their
% true positions.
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
% See also ASSEMBLELIVECHUNK.

period  = 0.0005;   % s; 2 kHz EMG sample period
numEmg  = 20;       % EMG subsamples per 100 Hz frame
numTrig = 10;       % trigger subsamples per frame
absTol  = 1e-12;    % s; round-off allowance on sample times

[srcState, ~] = hreflexMonitor.assembleLiveChunk([], 100, ...
    ones(numEmg, 1), ones(numEmg, 1), ones(numTrig, 1), period);
[srcState, chunk] = hreflexMonitor.assembleLiveChunk(srcState, 103, ...
    5 * ones(numEmg, 1), 6 * ones(numEmg, 1), 7 * ones(numTrig, 1), period);

verifyEqual(testCase, srcState.numLostFrames, 2);
verifyEqual(testCase, numel(chunk.tap), 3 * numEmg);
verifyTrue(testCase, all(isnan(chunk.tap(1:2 * numEmg))));
verifyTrue(testCase, all(isnan(chunk.h(1:2 * numEmg))));
verifyTrue(testCase, all(isnan(chunk.trig(1:2 * numEmg))));
verifyEqual(testCase, chunk.tap(2 * numEmg + 1:3 * numEmg), ...
    5 * ones(numEmg, 1));
verifyEqual(testCase, chunk.h(2 * numEmg + 1:3 * numEmg), ...
    6 * ones(numEmg, 1));
verifyEqual(testCase, chunk.times(2 * numEmg + 1), ...
    3 * numEmg * period, 'AbsTol', absTol);

end

function testTriggerIsRepeatedToEmgLength(testCase)
%TESTTRIGGERISREPEATEDTOEMGLENGTH Match EMG length.
%
%   A single trigger value per frame, as read live, and a 10-subsample
% trigger both fill the EMG length in order.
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
% See also ASSEMBLELIVECHUNK.

period  = 0.0005;   % s; 2 kHz EMG sample period
numEmg  = 20;       % EMG subsamples per 100 Hz frame
numTrig = 10;       % trigger subsamples per frame

[~, chunkOne] = hreflexMonitor.assembleLiveChunk([], 1, ...
    ones(numEmg, 1), ones(numEmg, 1), 4.3, period);
verifyEqual(testCase, chunkOne.trig, 4.3 * ones(numEmg, 1));

[~, chunkTen] = hreflexMonitor.assembleLiveChunk([], 1, ...
    ones(numEmg, 1), ones(numEmg, 1), (1:numTrig)', period);
verifyEqual(testCase, chunkTen.trig, ...
    repelem((1:numTrig)', numEmg / numTrig));

end

function testRepeatedFrameAddsNothing(testCase)
%TESTREPEATEDFRAMEADDSNOTHING Repeats are ignored.
%
%   A frame delivered twice yields an empty chunk and is counted, not
% treated as new data.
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
% See also ASSEMBLELIVECHUNK.

period  = 0.0005;   % s; 2 kHz EMG sample period
numEmg  = 20;       % EMG subsamples per 100 Hz frame

[srcState, ~] = hreflexMonitor.assembleLiveChunk([], 7, ...
    ones(numEmg, 1), ones(numEmg, 1), 1, period);
[srcState, chunk] = hreflexMonitor.assembleLiveChunk(srcState, 7, ...
    ones(numEmg, 1), ones(numEmg, 1), 1, period);

verifyEmpty(testCase, chunk.times);
verifyEqual(testCase, srcState.numRepeatedFrames, 1);
verifyEqual(testCase, srcState.numSamples, numEmg);

end

function testBackwardFrameNumberIsARestart(testCase)
%TESTBACKWARDFRAMENUMBERISARESTART Counted as new.
%
%   Frame numbers moving backward are counted as a restart, and data keeps
% flowing with no padding.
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
% See also ASSEMBLELIVECHUNK.

period  = 0.0005;   % s; 2 kHz EMG sample period
numEmg  = 20;       % EMG subsamples per 100 Hz frame

[srcState, ~] = hreflexMonitor.assembleLiveChunk([], 5000, ...
    ones(numEmg, 1), ones(numEmg, 1), 1, period);
[srcState, chunk] = hreflexMonitor.assembleLiveChunk(srcState, 10, ...
    ones(numEmg, 1), ones(numEmg, 1), 1, period);

verifyEqual(testCase, srcState.numRestarts, 1);
verifyEqual(testCase, numel(chunk.tap), numEmg);
verifyEqual(testCase, srcState.numLostFrames, 0);

end

function testLongStallPaddingIsCapped(testCase)
%TESTLONGSTALLPADDINGISCAPPED Padding is bounded.
%
%   A huge frame jump is fully counted as lost, but pads at most the capped
% number of frames.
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
% See also ASSEMBLELIVECHUNK.

period       = 0.0005;   % s; 2 kHz EMG sample period
numEmg       = 20;       % EMG subsamples per 100 Hz frame
maxPadFrames = 1000;     % mirrors ASSEMBLELIVECHUNK's cap

[srcState, ~] = hreflexMonitor.assembleLiveChunk([], 1, ...
    ones(numEmg, 1), ones(numEmg, 1), 1, period);
[srcState, chunk] = hreflexMonitor.assembleLiveChunk(srcState, 100002, ...
    ones(numEmg, 1), ones(numEmg, 1), 1, period);

verifyEqual(testCase, srcState.numLostFrames, 100000);
verifyEqual(testCase, numel(chunk.tap), (maxPadFrames + 1) * numEmg);

end
