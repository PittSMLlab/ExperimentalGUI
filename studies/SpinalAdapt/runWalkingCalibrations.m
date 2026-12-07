function isCalibration = runWalkingCalibrations(handles, profileDir, ...
    defaultSpeed)
%RUNWALKINGCALIBRATIONS Optionally run one H-reflex walking calibration.
%
%   Asks whether to run a calibration trial and at which treadmill speed,
% loads the corresponding profile, and starts the controller (GUI slot 14)
% through AdaptationGUI. RUNPROTOCOL_SPINALADAPTBOUTS calls it in a loop
% at the start of a visit, until the experimenter declines, and once at
% the end of the visit.
%
%   NOTE: slot 14 takes its calibration mode from the global
% isCalibration, which this function does not set; the caller receives the
% output only after the trial has run.
%
% Inputs:
%   handles      - struct; GUIDE handles structure from AdaptationGUI
%   profileDir   - char; path to directory containing calibration profiles
%   defaultSpeed - char; 'Slow' or 'Fast', preselected default in the
%                  speed-choice dialog (default: 'Slow')
%
% Outputs:
%   isCalibration - logical; true if the experimenter answered Yes to
%                   running a calibration trial (even if the speed dialog
%                   was then closed, so none ran), false otherwise
%
% Toolbox Dependencies:
%   None
%
% See also RUNPROTOCOL_SPINALADAPTBOUTS, ADAPTATIONGUI.

arguments
    handles
    profileDir   (1,:) char
    defaultSpeed (1,:) char ...
        {mustBeMember(defaultSpeed, {'Slow', 'Fast'})} = 'Slow'
end

% isDoneCalib = false;
% while ~isDoneCalib

global profilename

ctrlSlotNirsHreflex = 14;   % NirsHreflexArduinoOpenLoopWithAudio (GUI slot)

isCalibBtn = questdlg(['Do you want to run a Hreflex walking ' ...
    'calibration trial?']);
if strcmp(isCalibBtn, 'Yes')    % run dynamic (i.e., walking) calibration
    isCalibration = true;
    handles.popupmenu2.set('Value', ctrlSlotNirsHreflex);
    opts.Interpreter = 'none';
    opts.Default     = defaultSpeed;
    profileToGen = questdlg( ...
        sprintf('What TM speed to calibrate on? (Default is %s)', ...
        defaultSpeed), '', 'Fast', 'Slow', opts);
    switch profileToGen
        case 'Fast'
            profilename = fullfile(profileDir, 'CalibrationFast.mat');
            disp('Run Hreflex calibration with fast TM walking speed.');
        case 'Slow'
            profilename = fullfile(profileDir, 'CalibrationSlow.mat');
            disp('Run Hreflex calibration with slow TM walking speed.');
        otherwise
            disp('No response given, quit the script now.');
            return
    end
    manualLoadProfile([], [], handles, profilename);
    AdaptationGUI( ...
        'Execute_button_Callback', handles.Execute_button, [], handles);
else
    isCalibration = false;
end
end
