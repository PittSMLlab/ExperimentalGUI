function tests = testComputeMwaveTolerance()
%TESTCOMPUTEMWAVETOLERANCE Unit tests for the tolerance band.
%
%   Run with: runtests('testComputeMwaveTolerance').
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
% See also COMPUTEMWAVETOLERANCE.

tests = functiontests(localfunctions);

end

function testDefaultTenPercentBounds(testCase)
%TESTDEFAULTTENPERCENTBOUNDS Default band.
%
%   The default tolerance is +-10% of baseline.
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
% See also COMPUTEMWAVETOLERANCE.

bounds = hreflexMonitor.computeMwaveTolerance(2.0);
verifyEqual(testCase, bounds, [1.8 2.2], 'AbsTol', 1e-10);

end

function testCustomToleranceFraction(testCase)
%TESTCUSTOMTOLERANCEFRACTION Non-default band.
%
%   A non-default toleranceFraction scales the bounds accordingly.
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
% See also COMPUTEMWAVETOLERANCE.

bounds = hreflexMonitor.computeMwaveTolerance(2.0, [], ...
    'toleranceFraction', 0.20);
verifyEqual(testCase, bounds, [1.6 2.4], 'AbsTol', 1e-10);

end

function testIsWithinTolFlagsEachAmplitude(testCase)
%TESTISWITHINTOLFLAGSEACHAMPLITUDE Per-value flags.
%
%   In- and out-of-tolerance amplitudes are flagged correctly, including the
% inclusive boundary.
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
% See also COMPUTEMWAVETOLERANCE.

[~, isWithinTol] = hreflexMonitor.computeMwaveTolerance( ...
    2.0, [1.79 1.8 2.0 2.2 2.21]');
verifyEqual(testCase, isWithinTol, [false true true true false]');

end

function testEmptyMwaveReturnsEmptyFlags(testCase)
%TESTEMPTYMWAVERETURNSEMPTYFLAGS Bounds only.
%
%   A bounds-only call (mwaveMv omitted) returns an empty flag array rather
% than erroring.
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
% See also COMPUTEMWAVETOLERANCE.

[bounds, isWithinTol] = hreflexMonitor.computeMwaveTolerance(2.0);
verifyEqual(testCase, bounds, [1.8 2.2], 'AbsTol', 1e-10);
verifyEqual(testCase, isWithinTol, zeros(0, 0, 'logical'));

end

function testMmaxReferenceSetsHalfWidth(testCase)
%TESTMMAXREFERENCESETSHALFWIDTH M-max reference.
%
%   With an M-max reference, the half-width is the fraction of M-max,
% centered on the baseline.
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
% See also COMPUTEMWAVETOLERANCE.

bounds = hreflexMonitor.computeMwaveTolerance(2.0, [], ...
    'toleranceFraction', 0.25, 'referenceMv', 4.0);
verifyEqual(testCase, bounds, [1.0 3.0], 'AbsTol', 1e-10);

end

function testLowerBoundIsFlooredAtZero(testCase)
%TESTLOWERBOUNDISFLOOREDATZERO Lower bound floored at 0.
%
%   A target below 25% of M-max would give a negative lower bound; it is
% floored at 0, so only HIGH amplitudes fall outside the window.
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
% See also COMPUTEMWAVETOLERANCE.

[bounds, isWithinTol] = hreflexMonitor.computeMwaveTolerance(0.5, ...
    [0 0.01 1.375 1.4]', 'toleranceFraction', 0.25, 'referenceMv', 3.5);
verifyEqual(testCase, bounds, [0 1.375], 'AbsTol', 1e-10);
verifyEqual(testCase, isWithinTol, [true true true false]');

end

function testNonPositiveReferenceErrors(testCase)
%TESTNONPOSITIVEREFERENCEERRORS Non-positive reference rejected.
%
%   A zero or negative M-max is rejected rather than silently producing a
% zero-width window.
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
% See also COMPUTEMWAVETOLERANCE.

verifyError(testCase, @() hreflexMonitor.computeMwaveTolerance(1.0, [], ...
    'referenceMv', 0), 'computeMwaveTolerance:invalidReference');

end
