function [baselineMwaveMv, mMaxMv] = promptHreflexBaseline(leg)
%PROMPTHREFLEXBASELINE Prompt for a leg's baseline M-wave and M-max.
%
%   Asks the experimenter to type in the per-leg baseline (target) M-wave
% amplitude and M-max (mV), both read from that leg's walking calibration
% recruitment curve (HREFLEX.FITCAL / GENERATEHREFLEXRECRUITMENTCURVES),
% since that pipeline saves neither for this tool to load (FUTURE M-1).
% Both monitor entry points center the tolerance window on the baseline
% and set its half-width from M-max (COMPUTEMWAVETOLERANCE).
%
% Inputs:
%   leg - char; 'R' or 'L' -- which leg the prompt is for (display only)
%
% Outputs:
%   baselineMwaveMv - scalar; experimenter-entered baseline M-wave
%                     amplitude (mV)
%   mMaxMv          - scalar; experimenter-entered M-max (mV)
%
% Toolbox Dependencies:
%   None
%
% See also COMPUTEMWAVETOLERANCE, RUNHREFLEXMWAVEMONITOR,
%   RUNHREFLEXMWAVEMONITORLIVE.

arguments
    leg (1,1) char {mustBeMember(leg, {'R','L'})}
end

prompts = {sprintf(['%s leg baseline M-wave amplitude (mV), at the ' ...
    'selected stim. current:'], leg), ...
    sprintf('%s leg M-max (mV), the recruitment curve''s plateau:', leg)};
answer = inputdlg(prompts, 'H-Reflex Baseline M-Wave and M-Max', [1 60]);
if isempty(answer)
    error('promptHreflexBaseline:noSelection', ...
        'A baseline M-wave amplitude and M-max are required.');
end
baselineMwaveMv = str2double(answer{1});
mMaxMv          = str2double(answer{2});
if isnan(baselineMwaveMv) || baselineMwaveMv <= 0 ...
        || isnan(mMaxMv) || mMaxMv <= 0
    error('promptHreflexBaseline:invalidValue', ...
        'Baseline M-wave and M-max must both be positive numbers.');
end
if baselineMwaveMv > mMaxMv
    error('promptHreflexBaseline:baselineAboveMmax', ...
        ['Baseline M-wave (%g mV) is larger than M-max (%g mV). ' ...
        'Check for a swapped or mistyped entry.'], baselineMwaveMv, mMaxMv);
end

end
