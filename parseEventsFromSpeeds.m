function [eventSteps, eventNames] = parseEventsFromSpeeds(velL, velR)
%PARSEEVENTSFROMSPEEDS Parse speed profiles into trial phase boundaries.
%
%   Returns the stride indices where a phase transition occurs and a
% label for each transition. Detects Rest, tied walking, acceleration
% ramps, split-belt phases, post-split tied phases, and deceleration
% events.
%
% Inputs:
%   velL - left-belt speed profile, Nx1 column vector (mm/s)
%   velR - right-belt speed profile, Nx1 column vector (mm/s)
%
% Outputs:
%   eventSteps - numeric column vector of stride indices where a phase
%                transition occurs
%   eventNames - cell array of strings (same length as eventSteps) with
%                one of: 'Rest', 'Mid', 'AccRamp', 'Split', 'PostTied',
%                'DccRamp2Split', 'ChangeSpeedToSlow'
%
% Toolbox Dependencies:
%   None
%
% See also NIRSHREFLEXARDUINOOPENLOOPWITHAUDIO, NIRSEVENT.

accramp = [0; diff(velR) > 0];
moving = ~(velL == 0 | velR == 0);
split = (velL - velR) ~= 0;
splitramp = [0; diff(abs(velR - velL)) > 0];
accramp = accramp & (~splitramp);
% here 0 = rest, 1 = tied, 1.5 = ramp to tied, 2 = split, 3 = ramp to split
speedState = moving + splitramp + split + accramp * 0.5;
dcc = [0; diff(velR) < 0 & diff(velL) < 0 & moving(2:end)];
% In an abrupt protocol the first split stride is labeled as the ramp (a
% 1-stride ramp) and the next as full split; analysis may start from
% either. Steady walking starts at the first stride whose speed equals the
% previous stride's. Stride 1 is not a speed change, so a profile that
% starts walking with no rest needs that first event logged manually.
speedChanges = diff(speedState);
eventSteps = find(speedChanges) + 1;
% TODO: need to check compatibility
% Opening with at least 2 rest strides is assumed to be a full (long)
% rest, so stride 1 is logged as a Rest event.
if speedState(1) == 0 && speedChanges(1) == 0
    eventSteps = [1; eventSteps]; % include 1st rest event
end
eventType = speedState(eventSteps);

eventSteps = [eventSteps; find(dcc)];
[eventSteps, sortIdx] = sort(eventSteps);
eventType = [eventType; repmat(100, size(find(dcc)))];
eventType = eventType(sortIdx);

eventNames = cell(numel(eventSteps), 1);
for ii = 1:numel(eventType)
    en = eventType(ii);
    if en == 0
        eventNames{ii} = 'Rest';
    elseif en == 1 % this could be pre or post tied
        if ii >= 2 && strcmp(eventNames{ii - 1}, 'Split') %previously split
            eventNames{ii} = 'PostTied';
        else
            eventNames{ii} = 'Mid';
        end
    elseif en == 3
        eventNames{ii} = 'DccRamp2Split';
    elseif en == 2
        eventNames{ii} = 'Split';
    elseif en == 1.5
        eventNames{ii} = 'AccRamp';
    elseif en == 100
        eventNames{ii} = 'ChangeSpeedToSlow';
    end
    % NOTE: each name starts with a different letter because the letter
    % is the 1-character NIRS event code. The controller also logs these
    % names to the datlog, where labTools parses them: do not rename.
end

end
