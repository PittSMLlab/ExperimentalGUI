function profilePath = generateProfile_SixMinuteWalk(profileDir)
%GENERATEPROFILE_SIXMINUTEWALK Generate the 6-minute walk test profile.
%
%   Saves the self-paced profile (all-NaN velL/velR: no belt to control
% and no target pace) as SixMinuteWalk.mat in profileDir, creating the
% folder if needed. It is speed-independent, unlike every other
% SpinalAdapt profile, so the protocol script can create it first, run
% the walk test, and only then compute speeds and generate the rest with
% GENERATEPROFILES_SPINALADAPTBOUTS (Visit 1 only; both visits share
% them).
%
% Inputs:
%   profileDir - char; path to directory where the profile is saved
%
% Outputs:
%   profilePath - char; full path to the saved SixMinuteWalk.mat file
%
% Toolbox Dependencies:
%   None
%
% See also GENERATEPROFILES_SPINALADAPTBOUTS, RUNPROTOCOL_SPINALADAPTBOUTS.

if ~exist(profileDir, 'dir')
    mkdir(profileDir);
end

%% Generate Overground 6-Minute Walk Test Profile
% preallocate enough self-paced (NaN) strides that indexing never runs out
% before the experimenter presses the GUI Stop button at six minutes
sixMinWalkStrides = 1000;   % strides; margin above a fast per-leg
% cadence (~140 steps/min for 6 min = 840 steps) since trial length is
% experimenter-controlled, not profile-controlled
% TODO: confirm the per-leg basis of the 140 steps/min figure
velL = nan(sixMinWalkStrides, 1);
velR = velL;
profilePath = fullfile(profileDir, 'SixMinuteWalk.mat');
save(profilePath, 'velL', 'velR');

end
