%
%  FLY_F16  Runs the F-16 nonlinear simulation in real time with AVDS connection.
%
%  Usage: fly_f16;
%
%  Description:
%
%    This program starts the F-16 nonlinear simulation and 
%    AVDS connection, and saves the data in the standard 
%    SIDPAC fdata format when the simulation is stopped.  
%
%  Input:
%
%    None
%
%  Output:
%
%       t = time vector, s.
%   fdata = F-16 simulation data in standard SIDPAC format. 
%

%
%    Calls:
%      gen_f16_model.m
%      f16_avds_matlab_sim.m
%      buzz.m
%      f16_fltdatsel_ac_sim.m
%      f16_fds_init.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      10 Aug 2005 - Created and debugged, EAM.
%      25 Nov 2014 - Added pilot inputs to fdata, EAM.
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
%  Start AVDS first.
%
fprintf('\n\n First start AVDS.  Then come back to the MATLAB \n'),
fprintf(' command window and hit any key to continue ... \n\n'),pause,
%
%  First trim the nonlinear simulation.  
%
gen_f16_model;
fprintf('\n\n Trim complete \n\n')
%
%  Prompt to start AVDS.
%
fprintf('\n\n Mouse commands are: \n\n')
fprintf('\n  fore and aft movements = elevator input \n')
fprintf('\n  left and right movements = aileron input \n')
fprintf('\n  right button down + left and right movements = rudder input \n')
fprintf('\n  left button down + fore and aft movements = throttle input \n\n')
fprintf('\n\n Now go to AVDS and click the Simulation button, ')
fprintf('\n then the Start button \n\n')
%
%  F-16 nonlinear simulation, with AVDS interface.
%
[yh,th,uh,xh,etah]=f16_avds_matlab_sim(u0,x0,c);
%
%  Add 2 percent Gaussian white noise.
%
nselev=0.02;
y=buzz(yh,nselev,1);
%
%  Put the data in standard format.
%
u=uh;
t=th;
[fdata,t]=f16_fltdatsel_ac_sim(y,u,t,c);
fdata(:,[31:33])=etah(:,[2:4]);
fprintf('\n Data is stored in fdata, in standard order. \n\n')
fds=f16_fds_init;
fds.t=t;
fds.fdata=fdata;
fds.aircraft=c.ac;
fds.test_date=datestr(now,1);
return
