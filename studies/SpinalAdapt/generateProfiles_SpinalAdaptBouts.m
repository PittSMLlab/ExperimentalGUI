function profileDir = generateProfiles_SpinalAdaptBouts( ...
    slowSpeed, fastSpeed, fastestSpeed, profileDir)
%GENERATEPROFILES_SPINALADAPTBOUTS Generate speed and stim profiles.
%
%   Generates and saves speed (velL, velR) and H-reflex stimulus (stimL,
% stimR) profiles for each condition of the SpinalAdapt bout-based
% protocol: H-reflex walking calibration, the tied fastest-speed trial,
% and the pre-adaptation, adaptation, and post-adaptation bouts. The
% speed-independent walk test profile is generated earlier, by
% GENERATEPROFILE_SIXMINUTEWALK, because the walk test must run before
% these speeds are known.
%
%   The adaptation split profile is generated for both fast-leg
% assignments (AdaptSplitFastR.mat, AdaptSplitFastL.mat) rather than
% taking a fastLeg input, because Visit 2 reuses Visit 1's profiles with
% the fast leg flipped and must not regenerate anything;
% RUNPROTOCOL_SPINALADAPTBOUTS picks the matching file at run time.
%
%   Verify all parameters against the final approved protocol before data
% collection begins. See History-PilotStudy2/ for the Pilot Study 2
% original.
%
% Inputs:
%   slowSpeed    - double; slow belt speed (m/s), 50% of 6MWT speed
%   fastSpeed    - double; fast belt speed (m/s), 100% of 6MWT speed
%   fastestSpeed - double; fastest belt speed (m/s), 125% of 6MWT speed
%   profileDir   - char; path to directory where profiles are saved
%
% Outputs:
%   profileDir - char; path where profiles were saved (same as input)
%
% Toolbox Dependencies:
%   None
%
% See also GENERATEPROFILE_SIXMINUTEWALK, RUNPROTOCOL_SPINALADAPTBOUTS,
%   RUNWALKINGCALIBRATIONS.

arguments
    slowSpeed    (1,1) double
    fastSpeed    (1,1) double
    fastestSpeed (1,1) double
    profileDir   (1,:) char
end

if ~exist(profileDir, 'dir')
    mkdir(profileDir);
end

%% Define H-Reflex Walking Calibration Constants
calibStrides       = 400;   % strides; H-reflex calib trial length
calibSettleStrides = 5;     % strides; no-stim period at calib start

%% Generate H-Reflex Walking Calibration Profiles
% Build stim schedule: calibSettleStrides no-stim settle period, then
% stims at 2-stride intervals within each intensity level; 7-stride
% gap (6 rest strides + 1 stim) between intensity changes gives the
% experimenter time to adjust the stimulator knob.
stimSteps = [0 repmat(2, 1, 5), repmat([7 2 2 2 2 2], 1, 11)];
stimSteps = calibSettleStrides + cumsum(stimSteps);

% fast
velL = ones(calibStrides, 1) * fastSpeed;
velR = velL;
stimL = zeros(calibStrides, 1);
stimL(stimSteps) = 1;
stimR = stimL;
save(fullfile(profileDir, 'CalibrationFast.mat'), ...
    'velL', 'velR', 'stimL', 'stimR');

% slow
velL = ones(calibStrides, 1) * slowSpeed;
velR = velL;
save(fullfile(profileDir, 'CalibrationSlow.mat'), ...
    'velL', 'velR', 'stimL', 'stimR');

%% Define Training Protocol Constants
boutsPerTrial   = 10;   % bouts per training trial
rampStrides     = 3;    % strides; speed ramp from rest at bout start
ssStrides       = 10;   % strides; steady-state walking per bout
boutRestStrides = 30;   % strides; max rest-pad between bouts
fastestStrides  = 50;   % strides; TiedFastest trial length, incl. ramp

%% Build Per-Bout Speed and Stim Vectors
% Ramp: linear increase from rest to target speed over rampStrides.
rampFastBelt = (1:rampStrides)' / rampStrides * fastSpeed;
rampSlowBelt = (1:rampStrides)' / rampStrides * slowSpeed;

% Stim during SS: every steady-state stride is stimulated on both legs.
ssStim  = ones(ssStrides, 1);
restPad = zeros(boutRestStrides, 1);

%% Build Tied Fastest Trial Profile (Tied Walking, 3-Stride Ramp, No Stim)
% Structure: the bouts' linear ramp from rest (its last stride is already
% at fastestSpeed), then steady state, fastestStrides in all, no stim; the
% only time in the visit the participant walks at this speed. The ramp,
% rather than a change to the shared controller's belt acceleration,
% softens the start from standing. No rest pad: this trial runs on
% controlSpeedWithSteps_edit1_AudioCountDown (no fNIRS or H-reflex), which
% needs no Rest event, speaks its own start/stop countdown, and stops
% once all strides are taken.
rampFastestBelt = (1:rampStrides)' / rampStrides * fastestSpeed;

velL  = [rampFastestBelt; ...
    ones(fastestStrides - rampStrides, 1) * fastestSpeed];
velR  = velL;
stimL = zeros(fastestStrides, 1);
stimR = stimL;
save(fullfile(profileDir, 'TiedFastest.mat'), ...
    'velL', 'velR', 'stimL', 'stimR');

%% Build Pre-Adaptation Fast Bouts Profile (Tied Walking, 100%)
% Structure per bout: ramp to fastSpeed | SS at fastSpeed | rest pad.
boutVelFast  = [rampFastBelt; ones(ssStrides, 1) * fastSpeed];
boutStimFast = [zeros(rampStrides, 1); ssStim];

[velL, stimL] = buildBoutTrial(boutVelFast, boutStimFast, restPad, ...
    boutsPerTrial);
velR  = velL;
stimR = stimL;
save(fullfile(profileDir, 'PreAdaptFast.mat'), ...
    'velL', 'velR', 'stimL', 'stimR');

%% Build Pre-Adaptation Slow Bouts Profile (Tied Walking, 50%)
% Structure per bout: ramp to slowSpeed | SS at slowSpeed | rest pad.
boutVelSlow  = [rampSlowBelt; ones(ssStrides, 1) * slowSpeed];
boutStimSlow = [zeros(rampStrides, 1); ssStim];

[velL, stimL] = buildBoutTrial(boutVelSlow, boutStimSlow, restPad, ...
    boutsPerTrial);
velR  = velL;
stimR = stimL;
save(fullfile(profileDir, 'PreAdaptSlow.mat'), ...
    'velL', 'velR', 'stimL', 'stimR');

%% Build Post-Adaptation Slow Bouts Profile (Tied Walking, 50%)
% Identical in content to PreAdaptSlow, saved as a separate file so its
% fNIRS event labels are distinguishable by epoch (pre- vs. post-
% adaptation) even though the belt-speed structure is the same.
[velL, stimL] = buildBoutTrial(boutVelSlow, boutStimSlow, restPad, ...
    boutsPerTrial);
velR  = velL;
stimR = stimL;
save(fullfile(profileDir, 'PostAdaptSlow.mat'), ...
    'velL', 'velR', 'stimL', 'stimR');

%% Build Adaptation Split Bouts Profiles (Both Fast-Leg Assignments)
% Structure per bout: split ramp | SS at fast/slow speeds | rest pad.
% Both fast-leg variants are saved (see the description above): Visit 1
% puts the dominant, non-paretic, or matched leg on the fast belt, and
% Visit 2 the other leg.
boutStimSplit = [zeros(rampStrides, 1); ssStim];

[velSlow, stimSplit] = buildBoutTrial(boutVelSlow, boutStimSplit, ...
    restPad, boutsPerTrial);
velFast = buildBoutTrial(boutVelFast, boutStimSplit, restPad, ...
    boutsPerTrial);

velR = velFast;    % right belt fast, left belt slow
velL = velSlow;
stimL = stimSplit;
stimR = stimSplit;
save(fullfile(profileDir, 'AdaptSplitFastR.mat'), ...
    'velL', 'velR', 'stimL', 'stimR');

velL = velFast;    % left belt fast, right belt slow
velR = velSlow;
save(fullfile(profileDir, 'AdaptSplitFastL.mat'), ...
    'velL', 'velR', 'stimL', 'stimR');

end

%% Local Functions

function [vel, stim] = buildBoutTrial(boutVel, boutStim, restPad, nBouts)
%BUILDBOUTTRIAL Repeat one bout's speed and stim pattern with rest pads.
%
%   Concatenates nBouts repetitions of one bout (ramp + SS), each followed
% by the rest pad, for every bout-based trial in this file.
%
% Inputs:
%   boutVel  - Mx1 double; one bout's speed pattern (ramp + SS)
%   boutStim - Mx1 double; one bout's stim pattern (ramp + SS)
%   restPad  - Px1 double; rest-pad appended after every bout
%   nBouts   - scalar double; number of bouts to concatenate
%
% Outputs:
%   vel  - (nBouts*(M+P))x1 double; full-trial speed profile
%   stim - (nBouts*(M+P))x1 double; full-trial stim profile
%
% Toolbox Dependencies:
%   None
%
% See also GENERATEPROFILES_SPINALADAPTBOUTS.

vel  = repmat([boutVel;  restPad], nBouts, 1);
stim = repmat([boutStim; restPad], nBouts, 1);

end
