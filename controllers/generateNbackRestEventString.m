function nirsRestEventString = generateNbackRestEventString(eventorder, currentIndex)
%GENERATENBACKRESTEVENTSTRING Name the rest event before an N-back task.
%
%   Builds the Oxysoft event name for the rest period before the upcoming
% condition. Later fNIRS processing uses that rest as the baseline for the
% task that follows.
%
% Inputs:
%   eventorder - cell array of condition strings in the order run, for
%       example {'walk', 'stand0', 'stand1'}
%   currentIndex - index of the upcoming condition (1-based)
%
% Outputs:
%   nirsRestEventString - 'Rest_Before_<condition>', or 'LastRest' when
%       currentIndex is past the end of eventorder
%
% Toolbox Dependencies: None
%
% See also OGNBACKTASK, GENERATENIRSRESTEVENTSTRING.
%
% $Author: Shuqi Liu $	$Date: 2025/02/14 10:12:38 $	$Revision: 0.1 $
% Copyright: Sensorimotor Learning Laboratory 2025

disp('Generating rest string. CurrentIndex: ')
disp(currentIndex)
if (currentIndex > length (eventorder))
    nirsRestEventString = 'LastRest';
else
    nirsRestEventString = ['Rest_Before_' eventorder{currentIndex}];
end
end