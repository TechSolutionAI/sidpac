function [yh,th,uh,xh,etah]=f16_avds_matlab_sim(u0,x0,c)
%
%  F16_AVDS_MATLAB_SIM  F-16 nonlinear simulation using the data interface between AVDS and MATLAB.  
%
%  Usage: [yh,th,uh,xh,etah]=f16_avds_matlab_sim(u0,x0,c);
%
%  Description:
%
%    Nonlinear aircraft simulation using AVDS to MATLAB shared memory connection.
%    The aircraft model is implemented in MATLAB. 
%    Inputs to the aircraft model are sent through shared memory from AVDS to MATLAB.
%    Outputs from the aircraft model are sent through shared memory from MATLAB to AVDS.
%
%  To start the simulation:
%
%    1) Start AVDS
%    2) Load the simulation initialization file, e.g. "f16.sim.ini" for the F-16 aircraft.
%       From the AVDS menu select "File->Simulation Init->Open" and choose the file "f16.sim.ini".
%    3) Set the aircraft image by selecting "Initialize->Aircraft Image" and choosing the aircraft from the list.
%    4) In MATLAB, run the script by typing "f16_avds_matlab_sim(u0,x0,c);" (no quotes) 
%       at the MATLAB prompt.  To save the time histories to the MATLAB workspace, 
%       type "[yh,th,uh,xh,etah]=f16_avds_matlab_sim(u0,x0,c);".  
%    5) In AVDS, choose Simulation Mode and press the "Start" button.
%
%  To stop the simulation:
%
%    1) Press the AVDS "Stop" button.
%
%  Input:
%    
%     u0 = initial input vector.
%     x0 = initial state vector.
%      c = c.c(1) through c.c(9) = inertia constants.
%          c.mass  = aircraft mass, slugs.
%          c.xcg   = longitudinal CG location,
%                    distance normalized by the MAC.
%          c.xcgr  = reference longitudinal CG location,
%                    distance normalized by the MAC.
%          c.heng  = angular momentum for rotating mass
%                    of the propulsion system.
%          c.sarea = wing reference area, ft2.
%          c.bspan = wing span, ft.
%          c.cbar  = wing MAC, ft.
%          c.lim   = array of hard limits for the controls.
%          c.ac    = name of the aircraft, e.g. 'f16' for the F-16 aircraft.
%
%  Output:
%
%     yh = output vector time history = [ x, ax (g), ay (g), az (g), 
%                                         pdot (rad/s2), qdot (rad/s2), rdot (rad/s2), thrust (lbf) ].
%
%     th = time vector with sample times for yh, uh, xh, and etah.  
%
%     uh = input vector time history = [   thtl  (0 <= thtl <= 1.0)
%                                          stab  (deg)
%                                           ail  (deg)
%                                           rdr  (deg) ];  (possibly additional controls)
%
%     xh = state vector time history  = [    vt  (ft/s)
%                                          alpha (rad)
%                                           beta (rad)
%                                            phi (rad)
%                                            the (rad)
%                                            psi (rad)
%                                             p  (rad/s)
%                                             q  (rad/s)
%                                             r  (rad/s)
%                                            xe  (ft)
%                                            ye  (ft)
%                                             h  (ft)  
%                                            pow (percent, 0 <= pow <= 100) ];
%
%   etah = pilot input vector time history = [ thtl
%                                              lonstk
%                                              latstk
%                                              rudped ];
%

%
%    Calls:
%      ac_props.m, e.g. f16_props.m for the F-16 aircraft.
%      ac_setup.m, e.g. f16_setup.m for the F-16 aircraft.
%      atm.m
%      ac_deq.m
%      SimulationConnection.m
%      euler_limit.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Nov 2006 - Created and debugged, EAM.
%      29 Apr 2008 - Changed timing loop to eliminate variable time step, EAM.
%      05 Sep 2008 - Added Euler angle limiting, EAM.
%      27 Sep 2011 - Added pilot trigger excitation and stick shaping, EAM.
%      28 Feb 2012 - Renamed to f16_avds_matlab_sim.m, EAM.
%      28 Mar 2012 - Corrected stick gain error, added trigger-activated 
%                    excitation inputs if tp and up exist in the workspace, EAM.
%      25 Nov 2014 - Added output for pilot input vector etah, EAM.
%
%  Copyright (C) Eugene A. Morelli
%
%  This software and/or technical data carry no warranty 
%  of any kind, either expressed, implied, or statutory. 
%
%  Please email bug reports or suggestions for improvements to:
%
%      e.a.morelli@nasa.gov
%

%
%  Set up simulation parameters.
%
%  This is the connection ID number 
%  for the MATLAB_AC aircraft in AVDS.
%
ConnectionID = 2;
%
%  Define the indices for the input vector:
%
InRunning = 1; 
IndStabilator = 2;
IndAileron = 3; 	
IndRudder = 4;	
IndThrottle = 5; 
InElapsedTime = 6;
%
%  The following indices in the input vector 
%  have not been used by this Aircraft, 
%  and can be used to receive other signals from AVDS:
%
InToMATLAB01 = 7;	  
InToMATLAB02 = 8;   InToMATLAB03 = 9;	  
InToMATLAB04 = 10;  InToMATLAB05 = 11;	
InToMATLAB06 = 12;  InToMATLAB07 = 13;	
InToMATLAB08 = 14;  InToMATLAB09 = 15;	
InToMATLAB10 = 16;	
%
%  Total size of input (from AVDS) vector, must be the same 
%  size as the definition found in the 
%  SimulationConnection function for the AC type.
%
%  Intitialize input vector - the contents of this vector will be received from AVDS.
%
InputVector = zeros(16,1);  
simtime=0;
%
tp0=0;
ltrig=0;
trigcnt=0;
triglast=0;
%
%  Define the indices for the output vector:
%
OutPositionX = 1;	OutPositionY = 2;	OutPositionZ = 3;
OutRotationX = 4;	OutRotationY = 5;	OutRotationZ = 6;
OutAlpha  = 7;	    OutBeta  = 8;
OutG  = 9;
OutVelocity  = 10;
OutM  = 11;
OutDeltaRudder  = 12;   OutDeltaStabilator  = 13;   OutDeltaAileron  = 14;
OutEngine = 15;
%
%  The following indices in the output vector have not been used by this aircraft, 
%  and can be used to send other signals to AVDS:
%
OutToAVDS01 = 16; 
OutToAVDS02 = 17; OutToAVDS03 = 18; OutToAVDS04 = 19; 
OutToAVDS05 = 20; OutToAVDS06 = 21; OutToAVDS07 = 22; 
OutToAVDS08 = 23; OutToAVDS09 = 24; OutToAVDS10 = 25;
%
%  Total size of output (to AVDS) vector, must be the same size as the defintion found 
%  in the SimulationConnection function for the AC type:
%
%  Intitialize output vector - the contents of this vector will be sent to AVDS
%
OutputVector = zeros(25,1);
WasRunning = 0;	% flag to prevent exit before simulation has run once.
%
%  Aerodynamic data and engine data initialization.  
%
eval([c.ac,'_setup;']); 
d2r=pi/180;
%
%  Physical limits on the controls.
%
thtl_lim=c.lim(1,:);
stab_lim=c.lim(2,:);
ail_lim=c.lim(3,:);
rdr_lim=c.lim(4,:);
%
%  Control surface deflections are displayed 
%  at cdfac times the actual values.  
%
cdfac=1;
%
%  Find the number of states and controls for this aircraft.
%
ns=length(x0);
nc=length(u0);
%
% Stick gains for smoother open-loop flying.
%
thtl_gain=1;
stab_gain=0.65;
ail_gain=0.7;
rdr_gain=0.7;
%
%  AVDS joystick calibration constants to 
%  normalize the joystick inputs from AVDS 
%  to the range [-1,1], and the throttle input
%  from AVDS to [0,1].  These ranges apply  
%  for the AVDS joystick scale factor
%  and bias settings below:
%
%  X-scale:  2     Bias: -0.50
%  Y-scale:  2     Bias: -0.50
%  Z-scale:  1     Bias:  0.00
%  R-scale: -2     Bias: -0.50
%
%  Basic FCS calibration:
%
% stk_cal=[1;...
%          1;...
%          0.76335877862595;...
%          5.26315789473684];
%
%  FCS Not Used calibration:
%
stk_cal=ones(4,1);
%
%  Minimum and maximum values from the
%  joystick for range testing.  
%
umax=-999*ones(length(stk_cal),1);
umin=999*ones(length(stk_cal),1);
%
%  Loop counter is nloops.  
%
nloops=0;
%
%  Open the AVDS shared memory link
%
SimulationConnection('OpenConnection',ConnectionID,'AC');
%
%  Initialization flag.
%
init=0;
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%       Simulation Main Loop      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
while 1	% loop until the break is encountered
%
%  Retrive input vector from AVDS (from shared memory link).
%
  triglast=InputVector(InToMATLAB01);
  InputVector = SimulationConnection('ReceiveData',ConnectionID);
%
%  Trigger switch latch for excitation ON/OFF.
%
  if InputVector(InToMATLAB01)-triglast > 0
    trigcnt=trigcnt+1;
  else
    trigcnt=0;
  end
  if trigcnt >= 2 && simtime-tp0 > 0.5 && evalin('base','exist(''tp'',''var'')') 
    if ltrig==1 
      ltrig=0;
      fprintf('\n Excitation OFF \n'),
    else
      ltrig=1;
      fprintf('\n Excitation ON \n'),
    end
    trigcnt=0;
    tp0=simtime;
  end
%
%  The signal InputVector(InRunning) is a flag that tests 
%  whether AVDS is running in Simulation mode (1) or not (0).
%  The "WasRunning" flag is used to know when to stop the simulation.
%
  if ((InputVector(InRunning) == 0) && (WasRunning == 1)),
%
%  If the simulation has run and the alive flag is set to zero, 
%  stop the simulation  (Alive flag is set to 1 when AVDS is 
%  operating in Simulation mode).
%
%  Zero the Outputvector and sends to AVDS to clear Sharedfiles. 
%
    OutputVector = zeros(25,1);
    SimulationConnection('SendData',ConnectionID,OutputVector);
    break;	
  elseif (InputVector(InRunning) == 1),	
%
%  If AVDS is running in Simulation mode.
%
    WasRunning = 1;
%
%  Initialize the first time through.
%
    if (init==0)
%
%  Wait for AVDS to catch up, then get the input.
%
      pause(0.1);
      InputVector = SimulationConnection('ReceiveData',ConnectionID);
%
%  Numerical integration initialization.
%
      k=[23/12,-16/12,5/12]';
      xdp=zeros(ns,3);
      xd1=zeros(ns,1);
      xd2=zeros(ns,1);
      simtime=0;
      dt=0.02;
%
%  State and control vector initialization.
%
      xl=zeros(ns,1);
      x=zeros(ns,1);
      ul=zeros(nc,1);
      u=zeros(nc,1);
      xl(1)=InputVector(InToMATLAB07)*1.689; % vt (knots to ft/s conversion)
      xl(2)=InputVector(InToMATLAB10); % beta (rad)   
      xl(3)=InputVector(InToMATLAB09); % alpha (rad)
      xl(4)=0; % p initialized to 0 rad/s
      xl(5)=0; % q initialized to 0 rad/s
      xl(6)=0; % r initialized to 0 rad/s
      xl(7)=InputVector(InToMATLAB04)*d2r; % phi (deg to rad conversion)  
      xl(8)=InputVector(InToMATLAB05)*d2r; % theta (deg to rad conversion)
      xl(9)=InputVector(InToMATLAB06)*d2r; % psi (deg to rad conversion)
      xl(10)=0; % x starting position (ft)
      xl(11)=0; % y starting position (ft)
      xl(12)=InputVector(InToMATLAB03); % altitude starting position (ft)
%
%  Engine power input from AVDS ranges from 0-2, 
%  which is converted to 0-100 percent.  
%
      xl(13)=InputVector(InToMATLAB08)*100/2; 
%
%  Variables used to subtract initial alt, phi, theta, and psi from 
%  values sent to AVDS for display (this is a work-around for an AVDS bug). 
%
      b=xl(7);
      e=xl(8);
      d=xl(9);
      a=xl(12);
      if exist('x0','var')
        xl=x0;
      end
%
%  Control vector initialization.
%
      if exist('u0','var')
        ul=u0;
        u=u0;
      else
        u0=zeros(nc,1);
        ul=u0;
        u=u0;
      end
%
%  Stick deflection initialization.
%
      stk=stk_cal.*[InputVector(IndThrottle); ...
                    InputVector(IndStabilator); ...
                    InputVector(IndAileron); ...
                    InputVector(IndRudder)];
%
%  Stick and rudder shaping.
%
%       stk(2)=stk(2)*stk(2)*sign(stk(2));
%       stk(3)=stk(3)*stk(3)*sign(stk(3));
%       stk(4)=stk(4)*stk(4)*sign(stk(4));
%
%  Pilot input scaling.
%
      u(1:4)=[thtl_gain*thtl_lim(2)*stk(1); ...
              stab_gain*abs(stab_lim(1))*stk(2)+u0(2); ...
              ail_gain*ail_lim(2)*stk(3)+u0(3); ...
              rdr_gain*rdr_lim(2)*stk(4)+u0(4)];
%
%  Control limiting.
%
      u(1:4)=[max(thtl_lim(1),min([u(1),thtl_lim(2)])); ...
              max(stab_lim(1),min([u(2),stab_lim(2)])); ...
              max(ail_lim(1),min([u(3),ail_lim(2)])); ...
              max(rdr_lim(1),min([u(4),rdr_lim(2)]))];
%
%  Set up initial output vector to be sent to AVDS
%  for initialization.  
%
   	  OutputVector(OutPositionX) = xl(10);
   	  OutputVector(OutPositionY) = xl(11);
%
%  Initial alt, phi, theta, and psi subtracted from 
%  current values for correct display in AVDS (this is a work-around for an AVDS bug). 
%
      OutputVector(OutPositionZ) = xl(12)-a;
      OutputVector(OutRotationX) = (xl(7)-b)*d2r; % phi (rad to rad conversion) (work-around for another AVDS bug)
      OutputVector(OutRotationY) = (xl(8)-e)*d2r; % theta (rad to rad conversion) (work-around for another AVDS bug)
      OutputVector(OutRotationZ) = -(xl(9)-d)*d2r; % psi (rad to rad conversion) (work-around for another AVDS bug)
      OutputVector(OutAlpha) = xl(3);
      OutputVector(OutBeta) = xl(2);
      OutputVector(OutG) = cos(xl(7))*cos(xl(8));
      OutputVector(OutVelocity) = xl(1);
      mach=atm(xl(1),xl(12));
      OutputVector(OutM) = mach;
%
%  Exaggerate the displayed control surface motion by a factor of cdfac.
%
      OutputVector(OutDeltaStabilator) = ul(2)*cdfac*d2r; % port stabilator deflection (deg to rad conversion)
      OutputVector(OutDeltaAileron) = -ul(3)*cdfac*d2r; % port aileron deflection (deg to rad conversion)
      OutputVector(OutDeltaRudder) = -ul(4)*cdfac*d2r; % rudder deflection (deg to rad conversion)
      OutputVector(OutEngine) = 2*xl(13)/100; % engine range is 0-2 for 0-100 percent.
%      OutputVector(OutEngine) = 2*stk(1); % engine range is 0-2 for 0-100 percent.
%
%  The next two outputs are used to delflect the respective starboard control effectors.
%
      OutputVector(OutToAVDS01) = -ul(2)*cdfac*d2r; % starboard stabilator deflection (deg to rad conversion)
      OutputVector(OutToAVDS02) = ul(3)*cdfac*d2r; % starboard aileron deflection (deg to rad conversion)
%
%  Send output vector to AVDS.
%
      SimulationConnection('SendData',ConnectionID,OutputVector);
%
%  Real time and AVDS time initialization.
%
      t0=clock;
      tl=t0;
      time0=InputVector(InElapsedTime);
%
%  Initialization complete.
%
      init=1;
    end
%
%  Get the input from the joystick.
%
    stk=stk_cal.*[InputVector(IndThrottle); ...
                  InputVector(IndStabilator); ...
                  InputVector(IndAileron); ...
                  InputVector(IndRudder)];
%
%  Stick and rudder shaping.
%
%     stk(2)=stk(2)*stk(2)*sign(stk(2));
%     stk(3)=stk(3)*stk(3)*sign(stk(3));
%     stk(4)=stk(4)*stk(4)*sign(stk(4));
%
%  Pilot input scaling.
%
    u(1:4)=[thtl_gain*thtl_lim(2)*stk(1); ...
            stab_gain*abs(stab_lim(1))*stk(2)+u0(2); ...
            ail_gain*ail_lim(2)*stk(3)+u0(3); ...
            rdr_gain*rdr_lim(2)*stk(4)+u0(4)];
%
%  Add excitation inputs.
%
    if ltrig==1
      indx=round((simtime-tp0)/dt) + 1;
      if indx>=0 
        if indx<=evalin('base','length(tp)')
          u(2:4)=u(2:4) + evalin('base',['amp.*up(',num2str(indx),',:)''']);
        else
          ltrig=0;
          fprintf('\n Excitation OFF \n'),
        end
      end
    end
%
%  Control limiting.
%
    u(1:4)=[max(thtl_lim(1),min([u(1),thtl_lim(2)])); ...
            max(stab_lim(1),min([u(2),stab_lim(2)])); ...
            max(ail_lim(1),min([u(3),ail_lim(2)])); ...
            max(rdr_lim(1),min([u(4),rdr_lim(2)]))];
%
%  Control surface limiting.
%
%  Use this code to implement trim control surface deflections
%  at zero stick and rudder deflections.
%
%     u(1:4)=[max([thtl_lim(1),min([thtl_lim(2)*stk(1),thtl_lim(2)])]); ...
%             max([stab_lim(1),min([abs(stab_lim(1))*stk(2)+u0(2),stab_lim(2)])]); ...
%             max([ail_lim(1),min([ail_lim(2)*stk(3)+u0(3),ail_lim(2)])]); ...
%             max([rdr_lim(1),min([rdr_lim(2)*stk(4)+u0(4),rdr_lim(2)])])];
%
%  Use this code to implement control surface deflections
%  directly proportional to stick and rudder deflections.  
%
%     u(1:4)=[max(thtl_gain*[thtl_lim(1),min([thtl_lim(2)*stk(1),thtl_lim(2)])]); ...
%             max(stab_gain*[stab_lim(1),min([abs(stab_lim(1))*stk(2),stab_lim(2)])]); ...
%             max(ail_gain*[ail_lim(1),min([ail_lim(2)*stk(3),ail_lim(2)])]); ...
%             max(rdr_gain*[rdr_lim(1),min([rdr_lim(2)*stk(4),rdr_lim(2)])])];
%
%  Stick input range testing.
%
%    for j=1:4,
%      if stk(j)>umax(j)
%        umax(j)=stk(j);
%      end
%      if stk(j)<umin(j)
%        umin(j)=stk(j);
%      end
%    end
%    for j=1:4,
%      if u(j)>umax(j)
%        umax(j)=u(j);
%      end
%      if u(j)<umin(j)
%        umin(j)=u(j);
%      end
%    end
%
%  Numerical integration - 3rd order Adams-Bashforth
%  starting with 2nd order Runge-Kutta for initial steps.
%
%     if nloops < 2
%       xd1=ac_deq(ul,xl,c);
%       if nloops == 0
%         xdp=xd1*ones(1,3);
%       else
%         xdp(:,[2:3])=xdp(:,[1:2]);
%         xdp(:,1)=xd1;
%       end
%       xint=xl+dt*xd1/2;
%       uint=(ul+u)/2;
%       [xd2,accel,thrust,qbar,mach]=ac_deq(uint,xint,c);
%       x=xl+dt*xd2;
%       [x(7),x(8),x(9)]=euler_limit(x(7),x(8),x(9));
%       xdp(:,2-nloops)=ac_deq(u,x,c);
%     else
%       xdp(:,[2:3])=xdp(:,[1:2]);
%       [xdp(:,1),accel,thrust,qbar,mach]=ac_deq(u,xl,c);
%       x=xl + dt*xdp*k;
%       [x(7),x(8),x(9)]=euler_limit(x(7),x(8),x(9));
%     end
%
%  Numerical integration - 2nd order Runge-Kutta.
%
   xd1=ac_deq(ul,xl,c);
   xint=xl+dt*xd1/2;
   uint=(ul+u)/2;
   [xd2,accel,thrust,qbar,mach]=ac_deq(uint,xint,c);
   x=xl+dt*xd2;
   [x(7),x(8),x(9)]=euler_limit(x(7),x(8),x(9));
%
%  Numerical integration - Euler.  
%
%    uint=(ul+u)/2;
%    [xd1,accel,thrust,qbar,mach]=ac_deq(uint,xl,c);   
%    x=xl+dt*xd1;
%    [x(7),x(8),x(9)]=euler_limit(x(7),x(8),x(9));
%    
%  Keep alpha and beta in the proper range:
%  +/- 180 deg (+/- pi rad) 
%
    if abs(x(2)) > pi
      x(2)=x(2) - sign(x(2))*2*pi;
    end
    if abs(x(3)) > pi
      x(3)=x(3) - sign(x(3))*2*pi;
    end
%
%  Keep Euler angles in the proper range:
%
%  phi:   -pi rad <= phi < pi rad
%  the: -pi/2 rad <= the < pi/2 rad 
%  psi:     0 rad <= psi < 2*pi rad 
%
%  so that AVDS will render the dynamic image correctly.  
%
    [x(7),x(8),x(9)]=euler_limit(x(7),x(8),x(9));
%
%  Set up output vector to be sent to AVDS.
%
   	OutputVector(OutPositionX) = x(10);
   	OutputVector(OutPositionY) = x(11);
%
%  Initial alt, phi, theta, and psi subtracted from 
%  current values for correct display in AVDS (this is a work-around for AVDS bug). 
%
    OutputVector(OutPositionZ) = x(12)-a;
    OutputVector(OutRotationX) = (x(7)-b)*d2r;  % phi (rad to rad conversion) (work-around for another AVDS bug)
    OutputVector(OutRotationY) = (x(8)-e)*d2r;  % theta (rad to rad conversion) (work-around for another AVDS bug)
    OutputVector(OutRotationZ) = -(x(9)-d)*d2r; % psi (rad to rad conversion) (work-around for another AVDS bug)
    OutputVector(OutAlpha) = x(3);
    OutputVector(OutBeta) = x(2);
    OutputVector(OutG) = -accel(3);
   	OutputVector(OutVelocity) = x(1);
   	OutputVector(OutM) = mach;
%
%  Exaggerate the displayed control surface motion by a factor of cdfac.
%
    OutputVector(OutDeltaStabilator) = u(2)*cdfac*d2r; % port stabilator deflection (deg to rad conversion)
    OutputVector(OutDeltaAileron) = -u(3)*cdfac*d2r; % port aileron deflection (deg to rad conversion)
    OutputVector(OutDeltaRudder) = -u(4)*cdfac*d2r; % rudder deflection (deg to rad conversion)
    OutputVector(OutEngine) = 2*x(13)/100; % engine range is 0-2 for 0-100 percent.
%
%  The next two outputs are used to delflect the respective starboard control effectors.
%
   	OutputVector(OutToAVDS01) = -u(2)*cdfac*d2r; % starboard stabilator deflection (deg to rad conversion)
   	OutputVector(OutToAVDS02) = u(3)*cdfac*d2r; % starboard aileron deflection (deg to rad conversion)
   	OutputVector(OutToAVDS03) = u(4)*cdfac*d2r; % starboard rudder deflection (deg to rad conversion)
%
%  Send output vector to AVDS.
%
    SimulationConnection('SendData',ConnectionID,OutputVector);
%
%  Get ready for the next iteration.
%
    xl=x;
    ul=u;
    nloops=nloops+1;
%
%  Compute simulation times.
%
    simtime=simtime+dt;
    AVDStime=InputVector(InElapsedTime)-time0;
    realtime=etime(clock,t0);
    looptime=etime(clock,tl);
    tl=clock;
%
%    fprintf('\n\n MATLAB sim time = %7.3f ',simtime)
%    fprintf('\n AVDS time = %7.3f ',AVDStime)
%    fprintf('\n Real time = %7.3f ',realtime)
%    fprintf('\n Loop time = %7.3f ',looptime)
%    looptime=(InputVector(InElapsedTime)-time0)/nloops;
%
%  Save the output vector, time, control input vector, 
%  state vector, and pilot input vector.
%
    yh(nloops,:)=[x',accel',thrust];
    th(nloops)=simtime;
    uh(nloops,:)=u';
    xh(nloops,:)=x';
    etah(nloops,:)=stk';
%
%  Insert delay here to match loop time to real time.
%
    if nloops>1
      while toc<dt;end;
    end
    tic,
  end	%  elseif (InputVector(1) == 1),	
end %  while 1,
%
%  Output umin and umax for joystick testing.
%
% for j=1:4,
%   fprintf('\n umin(%1i) = %7.4f',j,umin(j)),
%   fprintf('\n umax(%1i) = %7.4f\n',j,umax(j)),
% end
%
%  Print out simulation run metrics.
%
fprintf('\n Average dt = %7.4f s ',simtime/nloops)
fprintf('\n Average loop time = %8.4f s ',realtime/nloops)
fprintf('\n (Real time)/(Sim Time) = %6.3f ',realtime/simtime)
%
%  Close the connection with AVDS.
%
SimulationConnection('CloseConnection');
%
%  Make time a column vector, and 
%  correct for the offset resulting 
%  from the first integration step.
%
th=cvec(th)-th(1);
%
%  Remove any NaN values, which occur  
%  when AVDS crashes.  
%
%  Ones indicate NaN at a specific time step.
%
if sum(sum(isnan(yh))) > 0
  nindx=find(sum(isnan(yh)) > 0);
  indx=isnan(yh(:,nindx));
  mindx=find(indx(:,1)==1, 1 ) - 1;
  for j=1:length(nindx)
    jindx=find(indx(j)==1, 1 ) - 1;
    if jindx < mindx
      mindx=jindx;
    end
  end
  yh=yh([1:mindx],:);
  th=th([1:mindx]);
  uh=uh([1:mindx],:);
  xh=xh([1:mindx],:);
  etah=etah([1:mindx],:);
end
fprintf('\n Maneuver length = %7.3f s \n\n',max(th))
return
