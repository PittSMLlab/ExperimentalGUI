function [RTOTime, LTOTime, RHSTime, LHSTime, commSendTime, commSendFrame] = ...
    controlSpeedWithSteps_edit1(velL, velR, FzThreshold, profilename)
%CONTROLSPEEDWITHSTEPS_EDIT1 Run a stride-indexed treadmill speed profile.
%
%   Sends the first entries of velL and velR as the starting belt speeds,
% then advances a belt's profile index on that leg's toe-off, detected
% from force-plate Fz, and sends a new command when either speed differs
% from the last one sent. The run ends when either leg has taken
% length(velL) steps, or when STOP is set; PAUSE holds the belts at zero.
% The GUI background turns red while the handrail force exceeds 25 N. At
% the end the treadmill is stopped according to the GUI checkboxes. The
% datlog is saved to ..\datlogs\ before the run, on pause, and after the
% run, when its times are also converted. NaN profile entries get no
% special handling.
%
% Inputs:
%   velL - left belt speed for each stride (mm/s), vector
%   velR - right belt speed for each stride (mm/s), vector of the same
%          length as velL (a mismatch only warns)
%   FzThreshold - force-plate stance threshold (N). A value below 30 logs
%          a warning but is still used.
%   profilename - profile name, appended to the datlog file name
%
% Outputs:
%   RTOTime - right toe-off times (serial date numbers), indexed by the
%          right step count; entries not reached are 0, except the last,
%          which holds the start time
%   LTOTime - left toe-off times, same layout
%   RHSTime - right heel-strike times, same layout
%   LHSTime - left heel-strike times, same layout
%   commSendTime - (2N-1)x6 array, N = length(velL)+1; only row 1 (clock
%          time of the first command) is filled
%   commSendFrame - (2N-1)x1 array of zeros (never filled)
%
% Toolbox Dependencies:
%   None. Needs ViconDataStreamSDK_DotNET.dll and the external functions
%   openTreadmillComm, getPayload, sendTreadmillPacket,
%   readTreadmillPacket, closeTreadmillComm and closeNexusIface.
%
% See also ADAPTATIONGUI, SMOOTHSTOP.

%% Initialize Globals and Parameters
global PAUSE%pause button value
global STOP
STOP = false;

% get handle to the GUI so displayed data can be updated
ghandle = guidata(AdaptationGUI);

%% Initialize Trial Log
datlog = struct();
buildTime = datetime('now');%timestamp
% buildtime is a serial date number in the saves made during the run and
% is converted to text at close; datenum() keeps that type, so its DATNM
% warning is suppressed
datlog.buildtime = datenum(buildTime); %#ok<DATNM>
temp = char(buildTime, 'dd_MMM_yyyy_HH_mm_ss');
[d, n, e] = fileparts(which(mfilename));...
savename = [[d '\..\datlogs\'] temp '_' profilename];
set(ghandle.sessionnametxt, 'String', [temp '_' n]);
datlog.session_name = savename;
datlog.errormsgs = {};
datlog.messages = {};
datlog.framenumbers.header = {'frame #','U Time','Relative Time'};
datlog.framenumbers.data = zeros(300*length(velR)+7200, 2);
datlog.forces.header = {'frame #','U time','Rfz','Lfz','Relative Time'};
datlog.forces.data = zeros(300*length(velR)+7200, 4);
datlog.stepdata.header = {'Step#','U Time','frame #','Relative Time'};
% empty cell theoretically big enough to house all the steps taken
datlog.stepdata.RHSdata = zeros(length(velR)+50, 3);
datlog.stepdata.RTOdata = zeros(length(velR)+50, 3);
datlog.stepdata.LHSdata = zeros(length(velL)+50, 3);
datlog.stepdata.LTOdata = zeros(length(velL)+50, 3);
datlog.inclineang = [];
datlog.speedprofile.velL = velL;
datlog.speedprofile.velR = velR;
datlog.TreadmillCommands.header = ...
    {'RBS','LBS','angle','U Time','Relative Time'};
datlog.TreadmillCommands.read = nan(300*length(velR)+7200, 4);
%nan(length(velR)+50,4);
datlog.TreadmillCommands.sent = nan(300*length(velR)+7200, 4);

%do initial save
try
    save(savename, 'datlog');
catch ME
    disp(ME);
end
%Default threshold
if nargin < 3
    FzThreshold = 30; %Newtons (30 is minimum for noise not to be an issue)
elseif FzThreshold < 30
    % NOTE: this only warns; the lower threshold is still used
%     warning = ['Warning: Fz threshold too low to be robust to noise, using 30N instead'];
    datlog.messages{end+1} = 'Warning: Fz threshold too low to be robust to noise, using 30N instead';
    disp('Warning: Fz threshold too low to be robust to noise, using 30N instead');
end

%Check that velL and velR are of equal length
N = length(velL)+1;
if length(velL) ~= length(velR)
    disp('WARNING, velocity vectors of different length!');
    datlog.messages{end+1} = ...
        'Velocity vectors of different length selected';
end

%% Connect to Nexus and Treadmill
try
    % [MyClient] = openNexusIface();
    % Previous connection code:
%     Client.LoadViconDataStreamSDK();
%     MyClient = Client();
%     Hostname = 'localhost:801'; %'localhost:801'
%     out = MyClient.Connect(Hostname);
%     out = MyClient.EnableMarkerData();
%     out = MyClient.EnableDeviceData();
%     MyClient.SetStreamMode(StreamMode.ServerPush);
    %MyClient.SetStreamMode(StreamMode.ClientPull);
    
    % Connect through the Vicon DataStream .NET SDK
    HostName = 'localhost:801';
%     fprintf( 'Loading SDK...' );
    addpath( '..\dotNET' );
    dssdkAssembly = which('ViconDataStreamSDK_DotNET.dll');
    if dssdkAssembly == ""
        [ file, path ] = uigetfile( '*.dll' );
        dssdkAssembly = fullfile( path, file );
      
    end

    NET.addAssembly(dssdkAssembly);
    MyClient = ViconDataStreamSDK.DotNET.Client();
    MyClient.Connect( HostName );
    % Enable some different data types
    out = MyClient.EnableSegmentData();
    out = MyClient.EnableMarkerData();
    out = MyClient.EnableUnlabeledMarkerData();
    out = MyClient.EnableDeviceData();
    
    MyClient.SetStreamMode( ...
        ViconDataStreamSDK.DotNET.StreamMode.ClientPull  );
    
catch ME
    disp('Error in creating Nexus Client Object/communications see datlog for details');
    datlog.errormsgs{end+1} = ...
        'Error in creating Nexus Client Object/communications';
    datlog.errormsgs{end+1} = ME;%store specific error
    disp(ME);
end
try
    t = openTreadmillComm();
catch ME
    disp('Error in creating TCP connection to Treadmill, see datlog for details...');
    datlog.errormsgs{end+1} = ...
        'Error in creating TCP connection to Treadmill';
    datlog.errormsgs{end+1} = ME;
    disp(ME);
%     log=['Error ocurred when opening communications with Nexus & Treadmill'];
%     listbox{end+1}=log;
%     disp(log);
end

try %So that if something fails, communications are closed properly
    % [FrameNo,TimeStamp,SubjectCount,LabeledMarkerCount,UnlabeledMarkerCount,DeviceCount,DeviceOutputCount] = NexusGetFrame(MyClient);
    MyClient.GetFrame();
    % listbox{end+1} = ['Nexus and Bertec Interfaces initialized: ' num2str(clock)];
    datlog.messages{end+1} = ...
        ['Nexus and Bertec Interfaces initialized: ' char(datetime('now'))];
    % set(ghandle.listbox1,'String',listbox);

    %Initiate variables
    new_stanceL = false;
    new_stanceR = false;
    phase = 0; %0= Double Support, 1 = single L support, 2= single R support
    LstepCount = 1;
    RstepCount = 1;
    % RTOTime(N)=TimeStamp;
    % LTOTime(N)=TimeStamp;
    % RHSTime(N)=TimeStamp;
    % LHSTime(N)=TimeStamp;
    RTOTime(N) = now; %#ok<TNOW1>
    LTOTime(N) = now; %#ok<TNOW1>
    RHSTime(N) = now; %#ok<TNOW1>
    LHSTime(N) = now; %#ok<TNOW1>
    commSendTime = zeros(2*N-1, 6);
    commSendFrame = zeros(2*N-1, 1);
    % stepFlag=0;

    % Read treadmill incline angle
    [RBS, LBS, cur_incl] = readTreadmillPacket(t);
    lastRead = tic; %timer since last treadmill read (throttle below)
    datlog.inclineang = cur_incl;
    read_theta = cur_incl;

    % Nimbus start sync: create a file on disk, deleted after the task
    tSync = tic;
    syncname = fullfile(tempdir, 'SYNCH.dat');
    [f, ~] = fopen(syncname, 'wb');
    fclose(f);
    disp(toc(tSync));

    disp('File creation time');


    %Send first speed command & store
    acc = 3500;
    % acc=400; %Changed by Dulce to test patients with stroke in the cerebellum w balance problems
    payload = getPayload(velR(1), velL(1), acc, acc, cur_incl);
    sendTreadmillPacket(payload, t);
    % record the command
    datlog.TreadmillCommands.firstSent = [velR(RstepCount), velL(LstepCount), acc, acc, cur_incl, now]; %#ok<TNOW1>
    commSendTime(1, :) = clock; %#ok<CLOCK>
    % record the command
    datlog.TreadmillCommands.sent(1, :) = ...
        [velR(RstepCount), velL(LstepCount), cur_incl, now]; %#ok<TNOW1>
    datlog.messages{end+1} = ...
        ['First speed command sent' char(datetime('now'))];
    datlog.messages{end+1} = ['Lspeed = ' num2str(velL(LstepCount)) ', Rspeed = ' num2str(velR(RstepCount))];

    %% Main loop

    old_velR = libpointer('doublePtr', velR(1));
    old_velL = libpointer('doublePtr', velL(1));
    frameind = libpointer('doublePtr', 1);
    framenum = libpointer('doublePtr', 0);
    while ~STOP %only runs if stop button is not pressed
        while PAUSE %only runs if pause button is pressed
            pause(0.2);
            datlog.messages{end+1} = ...
                ['Loop paused at ' char(datetime('now'))];
            disp(['Paused at ' char(datetime('now'))]);
            %bring treadmill to a stop and keep it there!...
            payload = getPayload(0, 0, 500, 500, cur_incl);
            %cur_incl
            sendTreadmillPacket(payload, t);
            %do a quick save
            try
                save(savename, 'datlog');
            catch ME
                disp(ME);
            end
            % change the old values so that the treadmill knows to resume
            % when the pause button is resumed
            old_velR.Value = 1;
            old_velL.Value = 1;
        end
        %newSpeed
        drawnow;
%     lastFrameTime=curTime;
%     curTime=clock;
%     elapsedFrameTime=etime(curTime,lastFrameTime);
        old_stanceL = new_stanceL;
        old_stanceR = new_stanceR;
    
        %Read frame, update necessary structures

        MyClient.GetFrame();
        framenum.Value = MyClient.GetFrameNumber().FrameNumber;
        datlog.framenumbers.data(frameind.Value, :) = ...
            [framenum.Value now]; %#ok<TNOW1>

        %Read treadmill, if enough time has elapsed since last read
        if toc(lastRead) > 0.1  %Only read if enough time has elapsed
            % also read what the treadmill is doing
            [RBS, LBS, read_theta] = readTreadmillPacket(t);
            lastRead = tic;
        end
    
        % record the read
        datlog.TreadmillCommands.read(frameind.Value, :) = ...
            [RBS, LBS, read_theta, now]; %#ok<TNOW1>
        set(ghandle.RBeltSpeed_textbox, 'String', num2str(RBS/1000));
        set(ghandle.LBeltSpeed_textbox, 'String', num2str(LBS/1000));
    
        frameind.Value = frameind.Value+1;
    
        % Read the force-plate and handrail channels
        Fz_R = MyClient.GetDeviceOutputValue( 'Right Treadmill', 'Fz' );
        Fz_L = MyClient.GetDeviceOutputValue( 'Left Treadmill', 'Fz' );
        datlog.forces.data(frameind.Value, :) = ...
            [framenum.Value now Fz_R.Value Fz_L.Value]; %#ok<TNOW1>
        Hx = MyClient.GetDeviceOutputValue( 'Handrail', 'Fx' );
        Hy = MyClient.GetDeviceOutputValue( 'Handrail', 'Fy' );
        Hz = MyClient.GetDeviceOutputValue( 'Handrail', 'Fz' );
        Hm = sqrt(Hx.Value^2+Hy.Value^2+Hz.Value^2);
%     keyboard
        %if handrail force is too high, notify the experimentor
        if (Hm > 25)
            set(ghandle.figure1, 'Color', [238/255, 5/255, 5/255]);
        else
            set(ghandle.figure1, 'Color', [1, 1, 1]);
        end
        %% This section was on    
%     if (Fz_R.Result.Value ~= 2) || (Fz_L.Result.Value ~= 2) %failed to find the devices, try the alternate name convention
        % Fall back to the alternate force-plate device names
        if ~strcmp(Fz_R.Result, 'Success') ...
                || ~strcmp(Fz_L.Result, 'Success')
            Fz_R = MyClient.GetDeviceOutputValue( 'Right', 'Fz' );
            Fz_L = MyClient.GetDeviceOutputValue( 'Left', 'Fz' );
%         if (Fz_R.Result.Value ~= 2) || (Fz_L.Result.Value ~= 2)
            if ~strcmp(Fz_R.Result, 'Success') ...
                    || ~strcmp(Fz_L.Result, 'Success')
                % stopUnloadVicon, the GUI can't find the forceplate values
                STOP = 1;
                disp('ERROR! Adaptation GUI unable to read forceplate data, check device names and function');
                datlog.errormsgs{end+1} = 'Adaptation GUI unable to read forceplate data, check device names and function';
            end
        end
        %%
        %read from treadmill
%     [RBS,LBS,theta] = getCurrentData(t);
%     set(ghandle.LBeltSpeed_textbox,'String',num2str(LBS/1000));
%     set(ghandle.RBeltSpeed_textbox,'String',num2str(RBS/1000));
    
        % Stance: Fz below -FzThreshold (N)
        new_stanceL = Fz_L.Value < -FzThreshold;
        new_stanceR = Fz_R.Value < -FzThreshold;
    
        LHS = new_stanceL && ~old_stanceL;
        RHS = new_stanceR && ~old_stanceR;
        LTO = ~new_stanceL && old_stanceL;
        RTO = ~new_stanceR && old_stanceR;
    
        % State machine: 0 = initial, 1 = single L, 2 = single R, 3 = DS
        % from single L, 4 = DS from single R
        switch phase
            case 0 %DS, only initial phase
                if RTO
                    phase = 1; %Go to single L
                    RstepCount = RstepCount+1;
%                 RTOTime(RstepCount) = TimeStamp;
                    RTOTime(RstepCount) = now; %#ok<TNOW1>
                    datlog.stepdata.RTOdata(RstepCount-1, ...
                        :) = ...
                        [RstepCount-1, now, framenum.Value]; %#ok<TNOW1>
                    set(ghandle.RBeltSpeed_textbox, 'String', ...
                        num2str(velR(RstepCount)/1000));
                elseif LTO %Go to single R
                    phase = 2;
                    LstepCount = LstepCount+1;
%                 LTOTime(LstepCount) = TimeStamp;
                    LTOTime(LstepCount) = now; %#ok<TNOW1>
                    datlog.stepdata.LTOdata(LstepCount-1, ...
                        :) = ...
                        [LstepCount-1, now, framenum.Value]; %#ok<TNOW1>
                    set(ghandle.LBeltSpeed_textbox, 'String', ...
                        num2str(velL(LstepCount)/1000));
                end
            case 1 %single L
                if RHS
                    phase = 3;
                    datlog.stepdata.RHSdata(RstepCount-1, ...
                        :) = ...
                        [RstepCount-1, now, framenum.Value]; %#ok<TNOW1>
%                 RHSTime(RstepCount) = TimeStamp;
                    RHSTime(RstepCount) = now; %#ok<TNOW1>
                    set(ghandle.Right_step_textbox, 'String', ...
                        num2str(RstepCount-1));
                    %plot cursor
                    plot(ghandle.profileaxes, RstepCount-1, ...
                        velR(RstepCount)/1000, 'o', 'MarkerFaceColor', ...
                        [1 0.6 0.78], 'MarkerEdgeColor', 'r');
                    drawnow;
                    % In case DS is too short and a full cycle misses the
                    % phase switch
                    if LTO
                        phase = 2;
                        LstepCount = LstepCount+1;
%                   LTOTime(LstepCount) = TimeStamp;
                        LTOTime(LstepCount) = now; %#ok<TNOW1>
                        datlog.stepdata.LTOdata(LstepCount ...
                            -1, :) = ...
                            [LstepCount-1, now, framenum.Value]; %#ok<TNOW1>
                        set(ghandle.LBeltSpeed_textbox, 'String', ...
                            num2str(velL(LstepCount)/1000));
                    end
                end
            case 2 %single R
                if LHS
                    phase = 4;
                    datlog.stepdata.LHSdata(LstepCount-1, ...
                        :) = ...
                        [LstepCount-1, now, framenum.Value]; %#ok<TNOW1>
%                 LHSTime(LstepCount) = TimeStamp;
                    LHSTime(LstepCount) = now; %#ok<TNOW1>
                    set(ghandle.Left_step_textbox, 'String', ...
                        num2str(LstepCount-1));
                    %plot cursor
                    plot(ghandle.profileaxes, LstepCount-1, ...
                        velL(LstepCount)/1000, 'o', 'MarkerFaceColor', ...
                        [0.68 0.92 1], 'MarkerEdgeColor', 'b');
                    drawnow;
                    % In case DS is too short and a full cycle misses the
                    % phase switch
                    if RTO
                        phase = 1;
                        RstepCount = RstepCount+1;
%                 RTOTime(RstepCount) = TimeStamp;
                        RTOTime(RstepCount) = now; %#ok<TNOW1>
                        datlog.stepdata.RTOdata(RstepCount ...
                            -1, :) = ...
                            [RstepCount-1, now, framenum.Value]; %#ok<TNOW1>
                        set(ghandle.RBeltSpeed_textbox, 'String', ...
                            num2str(velR(RstepCount)/1000));
                    end
                end
            case 3 %DS, coming from single L
                if LTO
                    phase = 2; %To single R
                    LstepCount = LstepCount+1;
%                 LTOTime(LstepCount) = TimeStamp;
                    LTOTime(LstepCount) = now; %#ok<TNOW1>
                    datlog.stepdata.LTOdata(LstepCount-1, ...
                        :) = ...
                        [LstepCount-1, now, framenum.Value]; %#ok<TNOW1>
                    %set(ghandle.LBeltSpeed_textbox,'String',num2str(velL(LstepCount)/1000));
                end
            case 4 %DS, coming from single R
                if RTO
                    phase = 1; %To single L
                    RstepCount = RstepCount+1;
%                 RTOTime(RstepCount) = TimeStamp;
                    RTOTime(RstepCount) = now; %#ok<TNOW1>
                    datlog.stepdata.RTOdata(RstepCount-1, ...
                        :) = ...
                        [RstepCount-1, now, framenum.Value]; %#ok<TNOW1>
                    %set(ghandle.RBeltSpeed_textbox,'String',num2str(velR(RstepCount)/1000));
                end
        end
   
    
        if LstepCount >= N || RstepCount >= N%if taken enough steps, stop
            break
            % Only send a command that differs from the previous one, so the
            % treadmill controller is not overloaded
        elseif (velR(RstepCount) ~= old_velR.Value) ...
                || (velL(LstepCount) ~= old_velL.Value)
            % && LstepCount<N && RstepCount<N
            payload = getPayload(velR(RstepCount), velL(LstepCount), ...
                acc, acc, cur_incl);
            sendTreadmillPacket(payload, t);
            % record the command
            datlog.TreadmillCommands.sent(frameind.Value, :) = [velR(RstepCount), velL(LstepCount), cur_incl, now]; %#ok<TNOW1>
            disp(['Packet sent, Lspeed = ' num2str(velL(LstepCount)) ', Rspeed = ' num2str(velR(RstepCount))])
            if (velR(RstepCount) ~= old_velR.Value)
                set(ghandle.RBeltSpeed_textbox, 'String', ...
                    num2str(velR(RstepCount)/1000));
            else %(velL(LstepCount) ~= old_velL.Value)
                set(ghandle.LBeltSpeed_textbox, 'String', ...
                    num2str(velL(LstepCount)/1000));
            end
        else
            %simply record what the treadmill should be doing
            %datlog.TreadmillCommands.sent(frameind.Value,:) = [velR(RstepCount),velL(LstepCount),cur_incl,now];%record the command
            % Left commented out: unnecessary, and slows saving later
        end
    
        old_velR.Value = velR(RstepCount);
        old_velL.Value = velL(LstepCount);
    
    %{
    %Every now & then, send an action
%     auxTime=clock;
%     elapsedCommTime=etime(auxTime,lastCommandTime);
%     if (elapsedCommTime>0.2)&&(LstepCount<N)&&(RstepCount<N)&&(stepFlag>0) %Orders are at least 200ms apart, only sent if a new step was detected, and max steps has not been exceeded.
%         [payload] = getPayload(velR(RstepCount+1),velL(LstepCount+1),1000,1000,cur_incl);
% %         ['length of payload is: ' num2str(length(payload))];
%         sendTreadmillPacket(payload,t);
%         lastCommandTime=clock;
%         commSendTime(LstepCount+RstepCount+1,:)=clock;
%         commSendFrame(LstepCount+RstepCount+1)=FrameNo;
%         stepFlag=0;
%         disp(['Packet sent, Lspeed = ' num2str(velL(LstepCount+1)) ', Rspeed = ' num2str(velR(RstepCount+1))])
%     end
    
%     if (LstepCount>=N) || (RstepCount>=N)
%         datlog.messages{end+1} = ['Reached the end of programmed speed profile, no further commands will be sent ' num2str(now)];
% %         log = ['Reached the end of programmed speed profile, no further commands will be sent ' num2str(clock)];
%         disp(['Reached the end of programmed speed profile, no further commands will be sent ' num2str(clock)]);
% %         listbox{end+1} = log;
% %         set(ghandle.listbox1,'String',listbox);
% %        if exist('MessageBox','var')
% %            delete(MessageBox)
% %             close(MessageBox);
% %            clear MessageBox
% %        end
%         break; %While loop
%     end
    %}
    end %While, when STOP button is pressed
    if STOP
        datlog.messages{end+1} = ['Stop button pressed at: ' char(datetime('now')) ' ,stopping... '];
%     log=['Stop button pressed, stopping... ' num2str(clock)];
%     listbox{end+1}=log;
        disp(['Stop button pressed, stopping... ' char(datetime('now'))]);
        set(ghandle.Status_textbox, 'String', 'Stopping...');
        set(ghandle.Status_textbox, 'BackgroundColor', 'red');
    else
    end
catch ME
    datlog.errormsgs{end+1} = 'Error ocurred during the control loop';
    datlog.errormsgs{end+1} = ME;
%     log=['Error ocurred during the control loop'];%End try
%     listbox{end+1}=log;
    disp( ...
        'Error ocurred during the control loop, see datlog for details...');
end
%% Closing routine
%End communications
try
    save(savename, 'datlog');
    % Delete the sync file in preparation for the next trial
    delete(syncname);
catch ME
    disp(ME);
end

%% Stop the Treadmill
try %stopping the treadmill
    %see if the treadmill is supposed to stop at the end of the profile
    if get(ghandle.StoptreadmillEND_checkbox, 'Value') == 1 && STOP ~= 1
        set(ghandle.Status_textbox, 'String', 'Stopping...');
        set(ghandle.Status_textbox, 'BackgroundColor', 'red');
        set(ghandle.figure1, 'Color', [1, 1, 1]);
        pause(0.5) % TODO: confirm whether this pause is needed
        smoothStop(t);
    %see if the treadmill should be stopped when the STOP button is pressed
    elseif get(ghandle.StoptreadmillSTOP_checkbox, 'Value') == 1 ...
            && STOP == 1
        set(ghandle.Status_textbox, 'String', 'Stopping');
        set(ghandle.Status_textbox, 'BackgroundColor', 'red');
        pause(0.3)
        smoothStop(t);
    end
    %Check if treadmill stopped, if not, try again:
    pause(1)
    [cur_speedR, cur_speedL, cur_incl] = readTreadmillPacket(t);
    stopped = cur_speedR == 0 && cur_speedL == 0;
    counter = 0;
    % Try 5 times to stop the treadmill smoothly
    while ~stopped && counter < 5
        disp('Treadmill did not stop when requested. Trying again.')
        %smoothStop(t)
        pause(1) %Give time to smoothStop to execute everything
        [cur_speedR, cur_speedL, cur_incl] = readTreadmillPacket(t)
        stopped = cur_speedR == 0 && cur_speedL == 0;
        counter = counter+1;
    end
    if counter >= 5
        disp('Could not stop treadmill after 5 attempts')
    end
    
catch ME
    datlog.errormsgs{end+1} = 'Error stopping the treadmill';
    datlog.errormsgs{end+1} = ME;
end
    
% pause(1)

%% Close Communications
disp('closing comms');
try
    closeNexusIface(MyClient);
%      MyClient.Disconnect();
    closeTreadmillComm(t);
%     keyboard
catch ME
    datlog.errormsgs{end+1} = ['Error ocurred when closing communications with Nexus & Treadmill at ' char(datetime('now'))];
    datlog.errormsgs{end+1} = ME;
%     log=['Error ocurred when closing communications with Nexus & Treadmill (maybe they were not open?) ' num2str(clock)];
%     listbox{end+1}=log;
    disp(['Error ocurred when closing communications with Nexus & Treadmill, see datlog for details ' char(datetime('now'))]);
    disp(ME);
end

%% Convert Datlog Times and Save
disp('converting time in datlog...');
%convert time data into clock format then re-save
datlog.buildtime = char(buildTime, 'dd-MMM-yyyy HH:mm:ss');

% NOTE: the relative-time columns (col 3, 4 or 5 of each block) feed
% labTools' SyncDatalog force-signal alignment and must stay
% bit-identical, so keep etime(datevec(...)): a datetime subtraction
% differs by up to ~5e-5 s.
%convert frame times
temp = find(datlog.framenumbers.data(:, 1) == 0, 1, 'first');
datlog.framenumbers.data(temp:end, :) = [];
for z = 1:temp-1
    datlog.framenumbers.data(z, 3) = etime(datevec(datlog.framenumbers.data(z, 2)), datevec(datlog.framenumbers.data(1, 2))); %#ok<DETIM>
end
%convert force times
datlog.forces.data(1, :) = [];
temp = find(datlog.forces.data(:, 1) == 0, 1, 'first');
% keyboard
datlog.forces.data(temp:end, :) = [];
for z = 1:temp-1
    datlog.forces.data(z, 5) = etime(datevec(datlog.forces.data(z, 2)), datevec(datlog.forces.data(1, 2))); %#ok<DETIM>
end
%convert RHS times
temp = find(datlog.stepdata.RHSdata(:, 1) == 0, 1, 'first');
datlog.stepdata.RHSdata(temp:end, :) = [];
for z = 1:temp-1
    datlog.stepdata.RHSdata(z, 4) = etime(datevec(datlog.stepdata.RHSdata(z, 2)), datevec(datlog.framenumbers.data(1, 2))); %#ok<DETIM>
end
%convert LHS times
temp = find(datlog.stepdata.LHSdata(:, 1) == 0, 1, 'first');
datlog.stepdata.LHSdata(temp:end, :) = [];
for z = 1:temp-1
    datlog.stepdata.LHSdata(z, 4) = etime(datevec(datlog.stepdata.LHSdata(z, 2)), datevec(datlog.framenumbers.data(1, 2))); %#ok<DETIM>
end
%convert RTO times
temp = find(datlog.stepdata.RTOdata(:, 1) == 0, 1, 'first');
datlog.stepdata.RTOdata(temp:end, :) = [];
for z = 1:temp-1
    datlog.stepdata.RTOdata(z, 4) = etime(datevec(datlog.stepdata.RTOdata(z, 2)), datevec(datlog.framenumbers.data(1, 2))); %#ok<DETIM>
end
%convert LTO times
temp = find(datlog.stepdata.LTOdata(:, 1) == 0, 1, 'first');
datlog.stepdata.LTOdata(temp:end, :) = [];
for z = 1:temp-1
    datlog.stepdata.LTOdata(z, 4) = etime(datevec(datlog.stepdata.LTOdata(z, 2)), datevec(datlog.framenumbers.data(1, 2))); %#ok<DETIM>
end

%convert command times
temp = all(isnan(datlog.TreadmillCommands.read(:, 1:4)), 2);
datlog.TreadmillCommands.read = datlog.TreadmillCommands.read(~temp, :);
for z = 1:temp-1
    % This fails when no frames were received
    datlog.TreadmillCommands.read(z, 5) = etime(datevec(datlog.TreadmillCommands.read(z, 4)), datevec(datlog.framenumbers.data(1, 2))); %#ok<DETIM>
end

% Print the first and last treadmill read times
try
    firstTMTime = datlog.TreadmillCommands.read(1, 4);
    lastTMTime = datlog.TreadmillCommands.read(end, 4);
    fprintf(['\n\nTreadmill First Packet Read Time. Universal Time: ', num2str(firstTMTime), '. Date Time: ', char(datetime(firstTMTime,'ConvertFrom','datenum'),'yyyy-MM-dd HH:mm:ss:SSS') '\n'])
    fprintf(['Treadmill Last Packet Read Time. Universal Time: ', num2str(lastTMTime), '. Date Time: ', char(datetime(lastTMTime,'ConvertFrom','datenum'),'yyyy-MM-dd HH:mm:ss:SSS') '\n\n'])
catch
    fprintf('Unable to get TM packets start and end time')
end

temp = all(isnan(datlog.TreadmillCommands.sent(:, 1:4)), 2);
datlog.TreadmillCommands.sent = datlog.TreadmillCommands.sent(~temp, :);
for z = 1:size(datlog.TreadmillCommands.sent, 1)
    datlog.TreadmillCommands.sent(z, 5) = etime(datevec(datlog.TreadmillCommands.sent(z, 4)), datevec(datlog.framenumbers.data(1, 2))); %#ok<DETIM>
end

disp('saving datlog...');
try
    save(savename, 'datlog');
catch ME
    disp(ME);
end

