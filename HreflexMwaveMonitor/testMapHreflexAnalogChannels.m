function tests = testMapHreflexAnalogChannels()
%TESTMAPHREFLEXANALOGCHANNELS Tests for the channel mapping.
%
%   Exercises MAPHREFLEXANALOGCHANNELS against a hand-built 'analogs'
% struct (no BTK or real C3D needed) using
% GENERATEHREFLEXRECRUITMENTCURVES' default sensor-order convention
% ('EMG<n>' fields; muscle assignment is metadata external to the file).
% Guards against treating muscle labels such as 'RSOL' as literal analog
% field names, which they never are. Run with:
% runtests('testMapHreflexAnalogChannels').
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
% See also MAPHREFLEXANALOGCHANNELS, HREFLEXSOURCEREPLAYC3D.

tests = functiontests(localfunctions);

end

function testResolvesDefaultSensorMapChannelsBySensorNumber(testCase)
%TESTRESOLVESDEFAULTSENSORMAPCHANNELSBYSENSORNUMBER By number.
%
%   EMG channels are resolved through the sensor-number map, not by matching
% the muscle label as a field name (fields are named 'EMG<n>' in a real
% C3D).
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
% See also MAPHREFLEXANALOGCHANNELS.

analogs = buildFakeAnalogs();
emgSensorMap = defaultEmgSensorMap();

[tapR, tapL, hR, hL, trigR, trigL] = ...
    hreflexMonitor.mapHreflexAnalogChannels(analogs, emgSensorMap, 'SOL');

% sensor 1 = RTAP -> EMG1; sensor 7 = RSOL -> EMG7; etc. (see
% BUILDFAKEANALOGS: EMG<k> is filled with the constant value k)
verifyEqual(testCase, tapR, ones(5, 1) * 1);
verifyEqual(testCase, tapL, ones(5, 1) * 8);
verifyEqual(testCase, hR, ones(5, 1) * 7);
verifyEqual(testCase, hL, ones(5, 1) * 13);
verifyEqual(testCase, trigR, ones(5, 1) * 101);
verifyEqual(testCase, trigL, ones(5, 1) * 102);

end

function testMuscleSelectionChangesWhichSensorIsUsed(testCase)
%TESTMUSCLESELECTIONCHANGESWHICHSENSORISUSED Muscle choice.
%
%   Selecting 'MG' resolves to the gastrocnemius sensors (5, 11) instead of
% soleus (7, 13).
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
% See also MAPHREFLEXANALOGCHANNELS.

analogs = buildFakeAnalogs();
emgSensorMap = defaultEmgSensorMap();

[~, ~, hR, hL, ~, ~] = ...
    hreflexMonitor.mapHreflexAnalogChannels(analogs, emgSensorMap, 'MG');

verifyEqual(testCase, hR, ones(5, 1) * 5);
verifyEqual(testCase, hL, ones(5, 1) * 11);

end

function testMissingChannelReturnsEmpty(testCase)
%TESTMISSINGCHANNELRETURNSEMPTY Absent field.
%
%   A muscle label whose sensor's analog field is absent (here RSOL)
% resolves to [] rather than erroring, so HREFLEXSOURCEREPLAYC3D can raise
% one clear missing-channel error.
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
% See also MAPHREFLEXANALOGCHANNELS, HREFLEXSOURCEREPLAYC3D.

analogs = buildFakeAnalogs();
analogs = rmfield(analogs, 'EMG7');   % drop the RSOL sensor
emgSensorMap = defaultEmgSensorMap();

[~, ~, hR, ~, ~, ~] = ...
    hreflexMonitor.mapHreflexAnalogChannels(analogs, emgSensorMap, 'SOL');

verifyEqual(testCase, hR, zeros(0, 0));

end

%% Local Functions

function analogs = buildFakeAnalogs()
%BUILDFAKEANALOGS Hand-built 'analogs' struct.
%
%   Follows btkGetAnalogs' field naming ('EMG<n>', descriptive trigger
% names). Each EMG<n> channel holds the constant n, so a test can confirm
% which sensor's data was returned.
%
% Inputs:
%   None
%
% Outputs:
%   analogs - struct with fields EMG1..EMG16 and the two stimulator
%             trigger fields
%
% Toolbox Dependencies:
%   None
%
% See also MAPHREFLEXANALOGCHANNELS.

analogs = struct();
for sensorNum = 1:16
    analogs.(['EMG' num2str(sensorNum)]) = ones(5, 1) * sensorNum;
end
analogs.Stimulator_Trigger_Sync_Right_Stimulator = ones(5, 1) * 101;
analogs.Stimulator_Trigger_Sync_Left__Stimulator = ones(5, 1) * 102;

end

function emgSensorMap = defaultEmgSensorMap()
%DEFAULTEMGSENSORMAP Default sensor-order mapping.
%
%   Matches HREFLEXSOURCEREPLAYC3D's default, which is
% GENERATEHREFLEXRECRUITMENTCURVES' own.
%
% Inputs:
%   None
%
% Outputs:
%   emgSensorMap - char; space-separated muscle labels in sensor order
%
% Toolbox Dependencies:
%   None
%
% See also HREFLEXSOURCEREPLAYC3D.

emgSensorMap = ['RTAP RTAD NA RPER RMG RLG RSOL LTAP LTAD LPER LMG ' ...
    'LLG LSOL NA NA sync1'];

end
