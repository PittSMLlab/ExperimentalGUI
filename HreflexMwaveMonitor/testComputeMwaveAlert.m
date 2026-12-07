function tests = testComputeMwaveAlert()
%TESTCOMPUTEMWAVEALERT Unit tests for the consecutive out-of-window rule.
%
%   Run with: runtests('testComputeMwaveAlert').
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
% See also COMPUTEMWAVEALERT.

tests = functiontests(localfunctions);

end

function testTwoOutDoesNotAlert(testCase)
%TESTTWOOUTDOESNOTALERT Two in a row is not enough.
%
%   Two out-of-window stimuli in a row are counted but do not alert.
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
% See also COMPUTEMWAVEALERT.

alert = hreflexMonitor.computeMwaveAlert([2.0; 1.0; 1.0], [1.8 2.2]);
verifyEqual(testCase, alert.numConsecutive, 2);
verifyFalse(testCase, alert.isAlert);
verifyEqual(testCase, alert.direction, 'LOW');

end

function testThreeOutAlerts(testCase)
%TESTTHREEOUTALERTS Three in a row alerts.
%
%   The third out-of-window stimulus raises the alert.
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
% See also COMPUTEMWAVEALERT.

alert = hreflexMonitor.computeMwaveAlert([2.0; 3; 3; 3], [1.8 2.2]);
verifyEqual(testCase, alert.numConsecutive, 3);
verifyTrue(testCase, alert.isAlert);
verifyEqual(testCase, alert.direction, 'HIGH');

end

function testInWindowStimulusResetsTheCount(testCase)
%TESTINWINDOWSTIMULUSRESETSTHECOUNT Run is cleared.
%
%   An in-window stimulus clears the run, and non-consecutive out-of-window
% stimuli never alert.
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
% See also COMPUTEMWAVEALERT.

alert = hreflexMonitor.computeMwaveAlert([3; 3; 2.0; 3; 2.0], [1.8 2.2]);
verifyEqual(testCase, alert.numConsecutive, 0);
verifyFalse(testCase, alert.isAlert);
verifyEmpty(testCase, alert.direction);

end

function testBoundsAreInsideTheWindow(testCase)
%TESTBOUNDSAREINSIDETHEWINDOW Inclusive bounds.
%
%   Matches COMPUTEMWAVETOLERANCE: values on the bounds are within the
% window.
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
% See also COMPUTEMWAVEALERT, COMPUTEMWAVETOLERANCE.

alert = hreflexMonitor.computeMwaveAlert([1.8; 2.2], [1.8 2.2]);
verifyEqual(testCase, alert.numConsecutive, 0);

end

function testMixedDirectionStillAlerts(testCase)
%TESTMIXEDDIRECTIONSTILLALERTS Both sides count.
%
%   Both sides of the window count toward the rule, reported as MIXED
% because no single current change would fix it.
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
% See also COMPUTEMWAVEALERT.

alert = hreflexMonitor.computeMwaveAlert([3; 1; 3], [1.8 2.2]);
verifyTrue(testCase, alert.isAlert);
verifyEqual(testCase, alert.direction, 'MIXED');

end

function testAllOutCountsFromTheFirstStimulus(testCase)
%TESTALLOUTCOUNTSFROMTHEFIRSTSTIMULUS Full-length run.
%
%   With no in-window stimulus yet, the run starts at the first stimulus.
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
% See also COMPUTEMWAVEALERT.

alert = hreflexMonitor.computeMwaveAlert([1; 1; 1; 1], [1.8 2.2]);
verifyEqual(testCase, alert.numConsecutive, 4);

end

function testCustomRequirement(testCase)
%TESTCUSTOMREQUIREMENT Non-default threshold.
%
%   NUMREQUIRED changes the alert threshold.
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
% See also COMPUTEMWAVEALERT.

alert = hreflexMonitor.computeMwaveAlert([1; 1], [1.8 2.2], ...
    'numRequired', 2);
verifyTrue(testCase, alert.isAlert);

end

function testEmptyInput(testCase)
%TESTEMPTYINPUT No stimuli.
%
%   No stimuli yet means no alert.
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
% See also COMPUTEMWAVEALERT.

alert = hreflexMonitor.computeMwaveAlert(zeros(0, 1), [1.8 2.2]);
verifyEqual(testCase, alert.numConsecutive, 0);
verifyFalse(testCase, alert.isAlert);

end
