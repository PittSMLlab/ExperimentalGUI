function transferData_PC1_C3(participantID, isSession1, threshTime)
%TRANSFERDATA_PC1_C3 Transfer one C3 session's PC1 data to the server.
%
%   Recursively copies files newer than threshTime to W:\Nathan\C3,
% creating non-existent folders and skipping files already there, then
% creates the session's Figures folder for later analysis:
%     Vicon folder   -> Data\<participantID>\Session#\PC1 and
%                       RawBackupData\<participantID>\Session#\PC1
%     speed profiles -> Data\<participantID>\Profiles
%     datlogs        -> Data\<participantID>\Session#\DataLogsUnsyncd
% Errors if the PC1 Vicon folder or its Data copy is missing; a source
% that fails to transfer only warns.
%
% Inputs:
%   participantID - char or string; participant ID (e.g., 'C3S15')
%   isSession1    - logical; true for session 1, false for session 2
%   threshTime    - datetime; only files modified after this time are
%                   copied ([] copies all files)
%
% Outputs:
%   None
%
% Toolbox Dependencies:
%   None (calls utils.transferDataSess in this repository's +utils)
%
% See also TRANSFERDATAANDSAVEC3D_PC2_C3, UTILS.TRANSFERDATASESS.

% TODO: update function to open a GUI for user input if no inputs provided
narginchk(3, 3);        % verify correct number of input arguments

% TODO: add error checks and set default value for 'threshTime'

% determine session name based on boolean input
sess = 'Session1';
if ~isSession1          % if current session is second walking session, ...
    sess = 'Session2';
end

% define data paths based on input parameters
dirPC1ExpGUI = 'C:\Users\Public\Documents\MATLAB\ExperimentalGUI';
dirPC1Profiles = fullfile(dirPC1ExpGUI, 'profiles', 'Stroke_CCC', ...
    participantID);
dirPC1Data = fullfile(['C:\Users\Public\Documents\Vicon Training\' ...
    'Stroke_CCC'], participantID, sess);
dirSrvrC3 = 'W:\Nathan\C3';
dirSrvrData = fullfile(dirSrvrC3, 'Data', participantID);
dirSrvrRaw = fullfile(dirSrvrC3, 'RawBackupData', participantID, sess);

% define source and destination paths in specified order
srcs = {dirPC1Data dirPC1Profiles ...
    dirPC1Data fullfile(dirPC1ExpGUI,'datlogs')};
dests = {fullfile(dirSrvrData, sess,'PC1') ...
    fullfile(dirSrvrData,'Profiles') fullfile(dirSrvrRaw,'PC1') ...
    fullfile(dirSrvrData, sess,'DataLogsUnsyncd')};

% check if PC1 data directory exists, else raise an error
if ~isfolder(dirPC1Data)
    error('PC1 data directory does not exist: %s\n', dirPC1Data);
end

% transfer data using utility function with error handling
try
    utils.transferDataSess(srcs, dests, threshTime); % transfer data
catch ME
    warning(ME.identifier, 'Data transfer failed: %s\n', ME.message);
    return;
end

% check if destination directory was created and populated
if ~isfolder(fullfile(dirSrvrData, sess, 'PC1'))
    error('Data transfer unsuccessful; destination folder not found.');
end

pathsCreate = {
    fullfile(dirSrvrData, sess,'Figures')
    };

for p = 1:length(pathsCreate)       % for each path to create, ...
    if ~isfolder(pathsCreate{p})    % if does not already exist, ...
        mkdir(pathsCreate{p});      % create it
    end
end

end

