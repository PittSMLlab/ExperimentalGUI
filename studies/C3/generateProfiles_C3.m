function dirProfile = generateProfiles_C3(participantID, legSlow, ...
    speedOGMid, speedOGFast)
%GENERATEPROFILES_C3 Generate and save the C3 study speed profiles.
%
%   Computes the study speeds from the overground walk tests and saves
% one MAT file per context specificity, cognition, and connectivity (C3)
% trial type, each holding the left and right belt speed vectors velL and
% velR (m/s): TM_Baseline_Mid1, TM_Baseline_Fast, OG_Baseline_Mid,
% TM_ShortExposure_Neg, TM_ShortExposure_Pos, TM_Baseline_Mid2,
% TM_Adaptation, TM_SplitBout, TM_SplitBout_Short, PostAdaptation, and
% PostAdaptation_Long. Existing files of the same name are overwritten.
% The fast speed is the lesser of 4/3 of 85% of speedOGMid and 85% of
% speedOGFast, the slow speed is half the fast speed, and the mid speed
% saved in the profiles is the mean of the two. legSlow is on the slow
% belt in every split profile except TM_ShortExposure_Neg, which puts it
% on the fast belt.
%
% NOTE: NWB wanted to keep inputs similar to the function
% ('Gen_Profiles_C3', where legSlow was 'sideAffected') used for
% participants C3S01-13.
%
% Inputs:
%   participantID - char or string; participant ID (e.g., 'C3S01' for
%                   participant with stroke 01)
%   legSlow       - char or string; 'R' or 'L' (case insensitive). Any
%                   value not starting with 'r' is treated as left
%   speedOGMid    - double scalar; self-selected comfortable overground
%                   speed (m/s) from the 6-Minute Walk Test
%   speedOGFast   - double scalar; fast overground speed (m/s) from the
%                   10-Meter Walk Test (utils.extractSpeedsNMWT returns
%                   10 m divided by the mean of the entered times)
% TODO: confirm which 10-Meter Walk Test trials are to be entered
%
% Outputs:
%   dirProfile - char; folder holding the saved MAT files
%                (...\profiles\Stroke_CCC\<participantID>\<R or L>_Slow)
%
% Toolbox Dependencies:
%   None
%
% See also RUNPROTOCOL_C3, UTILS.EXTRACTSPEEDSNMWT.

% define base directories and output folder path
dirBase = ['C:\Users\Public\Documents\MATLAB\ExperimentalGUI\profiles' ...
    '\Stroke_CCC'];
dirProfile = fullfile(dirBase, participantID, [upper(legSlow) '_Slow']);
if ~isfolder(dirProfile)            % if profile folder does not exist, ...
    mkdir(dirProfile)               % make it
end

% define speeds with adjustments for thresholds
speedMean = 0.85 * speedOGMid;      % initialize mid speed to 85% 6MWT
% fast speed is minimum of 4/3 mean speed or 85% OG fast speed
speedFast = min((4/3) * speedMean, 0.85 * speedOGFast);
speedSlow = speedFast / 2;          % compute slow speed for 2:1 ratio
speedMean = mean([speedFast speedSlow]);    % set mean to midpoint speed

% define and save each profile
% NOTE: the vectors hold one entry more than the stride counts in the
% headings below (e.g., 51 for 50 strides), likely for the controller's
% N = length(velL) + 1 stop condition
% TODO: confirm
numStrides = struct('short', 51, 'long', 151);

% TM Baseline Slow (50 strides) - NOT USED DURING C3 EXPERIMENT
% velL = speedSlow * ones(numStrides.short,1);
% velR = velL;
% save(fullfile(dirProfile,'TM_Baseline_Slow'),'velL','velR');

% TM Baseline Mid 1 (50 strides)
velL = speedMean * ones(numStrides.short, 1);
velR = velL;
save(fullfile(dirProfile, 'TM_Baseline_Mid1'), 'velL', 'velR');

% TM Baseline Fast (50 strides)
velL = speedFast * ones(numStrides.short, 1);
velR = velL;
save(fullfile(dirProfile, 'TM_Baseline_Fast'), 'velL', 'velR');

% OG Baseline Mid (150 strides)
velL = speedMean * ones(numStrides.long, 1);
velR = velL;
save(fullfile(dirProfile, 'OG_Baseline_Mid'), 'velL', 'velR');

% TM Short Exposure (Negative, 150 strides)
velL = speedMean*ones(numStrides.short-1, 1);% initial tied-belt mid speed
velR = velL;
if strncmpi(legSlow, 'r', 1)        % if right side slow, ...
    % ramp speed for 20 strides followed by 30 strides at full difference
    % left side slow, right side fast
    velL = [velL; linspace(speedMean,speedSlow,20)'; speedSlow*ones(30,1)];
    velR = [velR; linspace(speedMean,speedFast,20)'; speedFast*ones(30,1)];
else    % otherwise, left side fast, right side slow
    velL = [velL; linspace(speedMean,speedFast,20)'; speedFast*ones(30,1)];
    velR = [velR; linspace(speedMean,speedSlow,20)'; speedSlow*ones(30,1)];
end
velL = [velL; speedMean*ones(numStrides.short, 1)]; % final tied-belt mid
velR = [velR; speedMean*ones(numStrides.short, 1)];
save(fullfile(dirProfile, 'TM_ShortExposure_Neg'), 'velL', 'velR');

% TM Short Exposure (Positive, 150 strides)
velL = speedMean*ones(numStrides.short-1, 1);% initial tied-belt mid speed
velR = velL;
if strncmpi(legSlow, 'r', 1)        % if right side slow, ...
    % ramp speed for 20 strides followed by 30 strides at full difference
    % left side fast, right side slow
    velL = [velL; linspace(speedMean,speedFast,20)'; speedFast*ones(30,1)];
    velR = [velR; linspace(speedMean,speedSlow,20)'; speedSlow*ones(30,1)];
else    % otherwise, left side slow, right side fast
    velL = [velL; linspace(speedMean,speedSlow,20)'; speedSlow*ones(30,1)];
    velR = [velR; linspace(speedMean,speedFast,20)'; speedFast*ones(30,1)];
end
velL = [velL; speedMean*ones(numStrides.short, 1)]; % final tied-belt mid
velR = [velR; speedMean*ones(numStrides.short, 1)];
save(fullfile(dirProfile, 'TM_ShortExposure_Pos'), 'velL', 'velR');

% TM Baseline Mid 2 (150 strides)
velL = speedMean * ones(numStrides.long, 1);
velR = velL;
save(fullfile(dirProfile, 'TM_Baseline_Mid2'), 'velL', 'velR');

% TM Adaptation (150 strides each trial for six trials total)
if strncmpi(legSlow, 'r', 1)        % if right side is slow, ...
    velL = speedFast * ones(numStrides.long, 1);
    velR = speedSlow * ones(numStrides.long, 1);
else                                % otherwise, left side is slow, ...
    velL = speedSlow * ones(numStrides.long, 1);
    velR = speedFast * ones(numStrides.long, 1);
end
save(fullfile(dirProfile, 'TM_Adaptation'), 'velL', 'velR');

% TM Adaptation / Split-Walking Bouts (Session 2, 150 strides)
velL = speedMean*ones(25, 1);       % initial tied-belt mid speed
velR = velL;
if strncmpi(legSlow, 'r', 1)        % if right side slow, ...
    % left side fast, right side slow
    velL = [velL; speedFast * ones(100, 1)];        % 100 strides split 2:1
    velR = [velR; speedSlow * ones(100, 1)];
else    % otherwise, left side slow, right side fast
    velL = [velL; speedSlow * ones(100, 1)];
    velR = [velR; speedFast * ones(100, 1)];
end
velL = [velL; speedMean * ones(26, 1)];             % final tied-belt mid
velR = [velR; speedMean * ones(26, 1)];
save(fullfile(dirProfile, 'TM_SplitBout'), 'velL', 'velR');
% short bout: ends on the split belts (no final tied-belt segment), with
% stride 125 repeated as the extra last entry
velL = [velL(1:125); velL(125)];
velR = [velR(1:125); velR(125)];
save(fullfile(dirProfile, 'TM_SplitBout_Short'), 'velL', 'velR');

% OG or TM Post-Adaptation (150 strides each trial)
velL = speedMean * ones(numStrides.long, 1);
velR = velL;
save(fullfile(dirProfile, 'PostAdaptation'), 'velL', 'velR');

% OG Post-Adaptation Long Trial
velL = speedMean * ones(176, 1);
velR = velL;
save(fullfile(dirProfile, 'PostAdaptation_Long'), 'velL', 'velR');

end

