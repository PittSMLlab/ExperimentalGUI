
function [RatioR, RatioL, RatiomeanR, RatiomeanL, Rstd, Lstd, alphaR, alphaL, alphaRmean, alphaLmean, alphaRstd, alphaLstd, betameanR, betameanL, Rsci, Lsci, XmeanR, XmeanL, RatioXmeanR, RatioXmeanL, RsciX, LsciX] = ...
    Dulce_grad_betarev2(velL, velR, FzThreshold)
%DULCE_GRAD_BETAREV2 Run a speed profile and compute step geometry.
%
%   Follows velL and velR stride by stride, sending at most one command
% per 200 ms after a toe-off, and at gait events records the y distance
% between the hip midpoint (markers LGT and RGT) and each ankle (LANK,
% RANK). At heel strike it stores alpha and at toe-off beta; after the run
% it returns their ratios, means, standard deviations and the derived
% scale factors. The run ends when either leg reaches length(velL) steps
% or STOP is set.
% TODO: confirm the meaning of the scale factors Rsci, Lsci, RsciX, LsciX.
%
% NOTE: controller slot 12 cannot run: openNexusIface and NexusGetFrame
% are not defined in this repository.
%
% Inputs:
%   velL - left belt speed for each stride (mm/s)
%   velR - right belt speed for each stride (mm/s); a length mismatch
%          returns early
%   FzThreshold - force-plate stance threshold (N); optional, default 30.
%          A lower value is still used.
%
% Outputs:
%   RatioR - per-stride -beta/alpha ratios, right leg, zeros removed
%   RatioL - the same for the left leg
%   RatiomeanR - mean of RatioR
%   RatiomeanL - mean of RatioL
%   Rstd - standard deviation of RatiomeanR (a scalar)
%   Lstd - standard deviation of RatiomeanL (a scalar)
%   alphaR - right alpha values at heel strike, zeros removed
%   alphaL - left alpha values at heel strike, zeros removed
%   alphaRmean - mean of alphaR
%   alphaLmean - mean of alphaL
%   alphaRstd - standard deviation of alphaR
%   alphaLstd - standard deviation of alphaL
%   betameanR - mean right beta at toe-off
%   betameanL - mean left beta at toe-off
%   Rsci - right scale factor from the mean alpha, beta and ratio
%   Lsci - left scale factor, the same way
%   XmeanR - mean distance of the other ankle at right heel strike
%   XmeanL - the same at left heel strike
%   RatioXmeanR - mean right ratio using those distances
%   RatioXmeanL - mean left ratio using those distances
%   RsciX - right scale factor using those distances
%   LsciX - left scale factor using those distances
%
% Toolbox Dependencies:
%   None. Needs openNexusIface and NexusGetFrame (see NOTE) and the
%   external functions openTreadmillComm, getPayload, sendTreadmillPacket,
%   getCurrentData, closeNexusIface and closeTreadmillComm.
% TODO: confirm getCurrentData still exists; it is not in this
% repository (SMOOTHSTOP now uses readTreadmillPacket).
%
% See also ADAPTATIONGUI, SMOOTHSTOP.

%% Initialize Globals and Parameters
% global listbox%the text inside the log list on the GUI
global PAUSE %pause button value
global STOP
STOP = false;
global Rbetarecord
global Lbetarecord
global alphaR
global alphaL
global LTOp
global LHSp
global RTOp
global RHSp
global Xslow
global Xfast
Rbetarecord = zeros(10000, 1);%pre-allocate size for speed
Lbetarecord = zeros(10000, 1);
LTOp = 0;
LHSp = 0;
RTOp = 0;
RHSp = 0;
Xslow = 0;
Xfast = 0;


% Rbetarecord = 0;
% Lbetarecord = 0;
alphaR = 0;
alphaL = 0;


% get handle to the GUI so displayed data can be updated
ghandle = guidata(AdaptationGUI);

%Initiate timing
baseTime = clock;
curTime = baseTime;
lastCommandTime = baseTime;

%Default threshold
if nargin < 3
    FzThreshold = 30; %Newtons (30 is minimum for noise not to be an issue)
elseif FzThreshold < 30
    warning = ['Warning: Fz threshold too low to be robust to noise, using 30N instead'];
    %     disp(warning);
%     listbox{end+1} = warning;
%     set(ghandle.listbox1,'String',listbox);
end

%Check that velL and velR are of equal length
N = length(velL);
if length(velL) ~= length(velR)
    warning = ['Velocity vectors of different length'];
    %     disp(warning);
%     listbox{end+1} = warning;
%     set(ghandle.listbox1,'String',listbox);
    return
end

%% Connect to Nexus and Treadmill
try
    MyClient = openNexusIface();
    t = openTreadmillComm();
catch ME
    log = ['Error ocurred when opening communications with Nexus & Treadmill'];
%     listbox{end+1}=log;
    disp(log);
end

% try %So that if something fails, communications are closed properly
[FrameNo, TimeStamp, SubjectCount, LabeledMarkerCount, UnlabeledMarkerCount, DeviceCount, DeviceOutputCount] = NexusGetFrame(MyClient);

% listbox{end+1} = ['Nexus and Bertec Interfaces initialized: ' num2str(clock)];
% set(ghandle.listbox1,'String',listbox);

%Initiate variables
new_stanceL = false;
new_stanceR = false;
phase = 0; %0= Double Support, 1 = single L support, 2= single R support
LstepCount = 0;
RstepCount = 0;
RTOTime(N) = TimeStamp;
LTOTime(N) = TimeStamp;
RHSTime(N) = TimeStamp;
LHSTime(N) = TimeStamp;
commSendTime = zeros(2*N-1, 6);
commSendFrame = zeros(2*N-1, 1);
stepFlag = 0;

% Read treadmill speed, most importantly we want the current incline value
[cur_speedR, cur_speedL, cur_incl] = getCurrentData(t);
%Send first speed command
payload = getPayload(velR(1), velL(1), 1000, 1000, cur_incl);
sendTreadmillPacket(payload, t);
commSendTime(1, :) = clock;
% log1 = ['Packet sent, Lspeed = ' num2str(velL(LstepCount+1)) ', Rspeed = ' num2str(velR(RstepCount+1))];
% disp(log1);
% listbox{end+1} = log1;
% set(ghandle.listbox1,'String',listbox);

%Old Code...
%Initiate GUI with stop button
%MessageBox = msgbox( ['Stop Treadmill Loop ']);

%% Main loop
%while ishandle( MessageBox )
while ~STOP %only runs if stop button is not pressed
    while PAUSE %only runs if pause button is pressed
        pause(0.1);
%         log=['Paused at ' num2str(clock)];
%         disp(log)
%         listbox{end+1}=log;
        %bring treadmill to a stop and keep it there!...
        payload = getPayload(0, 0, 500, 500, cur_incl);
        sendTreadmillPacket(payload, t);
    end
    %newSpeed
    drawnow;
    lastFrameTime = curTime;
    curTime = clock;
    elapsedFrameTime = etime(curTime, lastFrameTime);
    old_stanceL = new_stanceL;
    old_stanceR = new_stanceR;
    
    %Read frame, update necessary structures
    [FrameNo, TimeStamp, SubjectCount, LabeledMarkerCount, UnlabeledMarkerCount, DeviceCount, DeviceOutputCount] = NexusGetFrame(MyClient);
    % Read the force-plate channels
    Fz_R = MyClient.GetDeviceOutputValue( 'Right Treadmill', 'Fz' );
    Fz_L = MyClient.GetDeviceOutputValue( 'Left Treadmill', 'Fz' );
    % failed to find the devices, try the alternate name convention
    if (Fz_R.Result.Value ~= 2) || (Fz_L.Result.Value ~= 2)
        Fz_R = MyClient.GetDeviceOutputValue( 'Right', 'Fz' );
        Fz_L = MyClient.GetDeviceOutputValue( 'Left', 'Fz' );
        if (Fz_R.Result.Value ~= 2) || (Fz_L.Result.Value ~= 2)
            STOP = 1;  %stop, the GUI can't find the forceplate values
            disp('ERROR! Adaptation GUI unable to read forceplate data, check device names and function');
            datlog.errormsgs{end+1} = 'Adaptation GUI unable to read forceplate data, check device names and function';
        end
    end
    %get marker data for the ankles and GT to be used in the state machine
    %to calculate gamma stuff...
    SubjectName = MyClient.GetSubjectName(1).SubjectName;
    LANK = MyClient.GetMarkerGlobalTranslation( SubjectName, 'LANK' );
    RANK = MyClient.GetMarkerGlobalTranslation( SubjectName, 'RANK' );
%     LHIP = MyClient.GetMarkerGlobalTranslation( SubjectName, 'LHIP' );
%     RHIP = MyClient.GetMarkerGlobalTranslation( SubjectName, 'RHIP' );
    LHIP = MyClient.GetMarkerGlobalTranslation( SubjectName, 'LGT' );
    RHIP = MyClient.GetMarkerGlobalTranslation( SubjectName, 'RGT' );
    LANK = LANK.Translation;
    RANK = RANK.Translation;
    LHIP = LHIP.Translation;
    RHIP = RHIP.Translation;
    LANK = LANK(2);
    RANK = RANK(2);
    LHIP = LHIP(2);
    RHIP = RHIP(2);
    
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
    
    % State machine: 0 = initial, 1 = single L, 2 = single R, 3 = DS from
    % single L, 4 = DS from single R
    switch phase
        case 0 %DS, only initial phase
            if RTO
                phase = 1; %Go to single L
                RstepCount = RstepCount+1;
                RTOTime(RstepCount) = TimeStamp;
                stepFlag = 1; %R step
%                 RTOp= RHIP-RANK;
%                 betaR(RstepCount+1)= RTOp;
            elseif LTO %Go to single R
                phase = 2;
                LstepCount = LstepCount+1;
                LTOTime(LstepCount) = TimeStamp;
                stepFlag = 2; %L step
%                 LTOp = LHIP-LANK;
%                 betaL(LstepCount+1)= LTOp;
            end
        case 1 %single L
            if RHS
                phase = 3;
%                 set(ghandle.Right_step_textbox,'String',num2str(LstepCount));
                %plot cursor
                plot(ghandle.profileaxes, RstepCount, ...
                    velR(RstepCount+1)/1000, 'o', 'MarkerFaceColor', ...
                    [1 0.6 0.78], 'MarkerEdgeColor', 'r');
                set(ghandle.Right_step_textbox, 'String', ...
                    num2str(RstepCount));
                drawnow;
%                 disp('RHS position');
                RHSp = (abs(RHIP+LHIP)/2)-RANK;
                alphaR(RstepCount+1) = RHSp;
                %now calculate gamma
                RatioR(RstepCount+1) = -(RTOp)/RHSp;
                Xslow = (abs(RHIP+LHIP)/2)-LANK;
                Xslow2(RstepCount+1) = Xslow;
%                 RatioXright(RstepCount+1)=-(Xfast)/RHSp;
                
            end
        case 2 %single R
            if LHS
                phase = 4;
%                 set(ghandle.Left_step_textbox,'String',num2str(LstepCount));
                %plot cursor
                plot(ghandle.profileaxes, LstepCount, ...
                    velL(LstepCount+1)/1000, 'o', 'MarkerFaceColor', ...
                    [0.68 0.92 1], 'MarkerEdgeColor', 'b');
                set(ghandle.Left_step_textbox, 'String', ...
                    num2str(LstepCount));
                drawnow;
%                 disp('LHS position');
                LHSp = (abs(RHIP+LHIP)/2)-LANK;
                alphaL(LstepCount+1) = LHSp;
                RatioL(LstepCount+1) = -(LTOp)/LHSp;
                Xfast = (abs(RHIP+LHIP)/2)-RANK;
                Xfast2(LstepCount+1) = Xfast;
%                 RatioXleft(LstepCount+1) =-(Xslow)/LHSp;
                
            end
        case 3 %DS, coming from single L
            if LTO
                phase = 2; %To single R
                LstepCount = LstepCount+1;
                stepFlag = 2; %Left step
                LTOp = (abs(RHIP+LHIP)/2)-LANK;
                betaL(LstepCount+1) = LTOp;
                RatioXleft(LstepCount+1) = -(Xslow)/LHSp;
            end
        case 4 %DS, coming from single R
            if RTO
                phase = 1; %To single L
                RstepCount = RstepCount+1;
                stepFlag = 1; %R step
                RTOp = (abs(RHIP+LHIP)/2)-RANK;
                betaR(RstepCount+1) = RTOp;
                RatioXright(RstepCount+1) = -(Xfast)/RHSp;
            end
    end
    
    
    %Every now & then, send an action
    auxTime = clock;
    elapsedCommTime = etime(auxTime, lastCommandTime);
    % Orders are at least 200ms apart, only sent if a new step was detected,
    % and max steps has not been exceeded.
    if (elapsedCommTime > 0.2)&&(LstepCount < N)&&(RstepCount < N) ...
            &&(stepFlag > 0)
        payload = getPayload(velR(RstepCount+1), velL(LstepCount+1), ...
            1000, 1000, cur_incl);
        sendTreadmillPacket(payload, t);
        lastCommandTime = clock;
        commSendTime(LstepCount+RstepCount+1, :) = clock;
        commSendFrame(LstepCount+RstepCount+1) = FrameNo;
        stepFlag = 0;
%         disp(['Packet sent, Lspeed = ' num2str(velL(LstepCount+1)) ', Rspeed = ' num2str(velR(RstepCount+1))])
    end
    
    if (LstepCount >= N) || (RstepCount >= N)
        log = ['Reached the end of programmed speed profile, no further commands will be sent ' num2str(clock)];
        break; %While loop
    end
end %While, when STOP button is pressed
if STOP
    log = ['Stop button pressed, stopping... ' num2str(clock)];
%     listbox{end+1}=log;
    disp(log);
else
end
% catch ME
%     log=['Error ocurred during the control loop'];%End try
% %     listbox{end+1}=log;
%     disp(log);
% end
%% Closing routine
%End communications

%see if the treadmill is supposed to stop at the end of the profile
if get(ghandle.StoptreadmillEND_checkbox, 'Value') == 1 && STOP ~= 1
    set(ghandle.Status_textbox, 'String', 'Stopping...');
    set(ghandle.Status_textbox, 'BackgroundColor', 'red');
    pause(1)%provide a little time to collect the last steps and so forth
    smoothStop(t);
else
end

%see if the treadmill should be stopped when the STOP button is pressed
if get(ghandle.StoptreadmillSTOP_checkbox, 'Value') == 1 && STOP == 1
    
%     set(ghandle.Status_textbox,'String','Stopped');
%     set(ghandle.Status_textbox,'BackgroundColor','red');
    smoothStop(t);

else
end



try
    closeNexusIface(MyClient);
    closeTreadmillComm(t);
catch ME
    log = ['Error ocurred when closing communications with Nexus & Treadmill (maybe they were not open?) ' num2str(clock)];
%     listbox{end+1}=log;
    disp(log);
end

%% Compute Gait Summary Outputs
RatioR(RatioR == 0) = [];
RatioL(RatioL == 0) = [];
RatiomeanR = mean(RatioR, 'omitnan');
RatiomeanL = mean(RatioL, 'omitnan');
Rstd = std(RatiomeanR, 'omitnan');
Lstd = std(RatiomeanL, 'omitnan');
alphaR(alphaR == 0) = [];
alphaL(alphaL == 0) = [];
alphaRmean = mean(alphaR, 'omitnan');
alphaLmean = mean(alphaL, 'omitnan');
alphaRstd = std(alphaR, 'omitnan');
alphaLstd = std(alphaL, 'omitnan');
betaR(betaR == 0) = [];
betaL(betaL == 0) = [];
betameanR = mean(betaR, 'omitnan');
betameanL = mean(betaL, 'omitnan');
Rsci = 0.25*(1/(alphaRmean+1/(1+RatiomeanR) ...
    *(abs(betameanR)-RatiomeanR*alphaRmean)))*1000;
Lsci = 0.25*(1/(alphaLmean+1/(1+RatiomeanL) ...
    *(abs(betameanL)-RatiomeanL*alphaLmean)))*1000;
Xfast2(Xfast2 == 0) = [];
Xslow2(Xslow2 == 0) = [];
XmeanR = mean(Xfast2, 'omitnan');
XmeanL = mean(Xslow2, 'omitnan');
RatioXleft(RatioXleft == 0) = [];
RatioXright(RatioXright == 0) = [];
RatioXleft(RatioXleft == inf) = [];
RatioXright(RatioXright == inf) = [];
RatioXmeanL = mean(RatioXleft, 'omitnan');
RatioXmeanR = mean(RatioXright, 'omitnan');
RsciX = 0.25*(1/(alphaRmean+1/(1+RatioXmeanR) ...
    *(abs(XmeanR)-RatioXmeanR*alphaRmean)))*1000;
LsciX = 0.25*(1/(alphaLmean+1/(1+RatioXmeanL) ...
    *(abs(XmeanL)-RatioXmeanL*alphaLmean)))*1000;











%}