function nirsRestEventString = generateNirsRestEventString(eventorder, currentIndex)
%GENERATENIRSRESTEVENTSTRING Name the rest event before an alphabet task.
%
%   Builds the Oxysoft event name for the rest period before the upcoming
% task of the fNIRS alphabet dual task.
%
% Inputs:
%   eventorder - numeric task codes in the order run: 1 stand and alphabet
%       A, 2 walk and alphabet A, 3 walk, 4 stand and alphabet 3A, 5 walk
%       and alphabet 3A, 6 stand and alphabet B, 7 walk and alphabet B,
%       8 stand and alphabet 3B, 9 walk and alphabet 3B
%   currentIndex - index of the upcoming task (1-based)
%
% Outputs:
%   nirsRestEventString - 'Rest_Before_<task>', or 'LastRest' when
%       currentIndex is past the end of eventorder
%
% Toolbox Dependencies: None
%
% See also NIRSAUTOMATICITYASSESSMENT, NIRSEVENT.

disp('Generating rest string. CurrentIndex: ')
disp(currentIndex)
if (currentIndex > length (eventorder))
    nirsRestEventString = 'LastRest';
elseif (eventorder(currentIndex) == 1) %next is stand and alphabet
    nirsRestEventString = 'Rest_Before_Stand_And_Alphabet_A';
elseif (eventorder(currentIndex) == 2) %next is walk and alphabet
    nirsRestEventString = 'Rest_Before_Walk_And_Alphabet_A';
elseif (eventorder(currentIndex) == 3) %next is walk
    nirsRestEventString = 'Rest_Before_Walk';
elseif (eventorder(currentIndex) == 4)
    nirsRestEventString = 'Rest_Before_Stand_And_Alphabet_3A';
elseif (eventorder(currentIndex) == 5)
    nirsRestEventString = 'Rest_Before_Walk_And_Alphabet_3A';
elseif (eventorder(currentIndex) == 6)
    nirsRestEventString = 'Rest_Before_Stand_And_Alphabet_B';
elseif (eventorder(currentIndex) == 7)
    nirsRestEventString = 'Rest_Before_Walk_And_Alphabet_B';
elseif (eventorder(currentIndex) == 8)
    nirsRestEventString = 'Rest_Before_Stand_And_Alphabet_3B';
elseif (eventorder(currentIndex) == 9)
    nirsRestEventString = 'Rest_Before_Walk_And_Alphabet_3B';
end
end