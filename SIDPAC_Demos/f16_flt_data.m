function [fdata,t] = f16_flt_data(up,t,snr,lai,lplot)
%
%  F16_FLT_DATA  Generates simulated flight data using the F-16 nonlinear simulation.
%
%  Usage: [fdata,t] = f16_flt_data(up,t,snr,lai,lplot);
%
%  Description:
%
%    Generates simulated noisy flight data using the F-16 nonlinear simulation.  
%
%
%  Input:
%
%       up = matrix of column vector perturbation inputs (optional, default = 3-axis doublets with t=[0:0.02:10]').
%        t = time vector.
%      snr = signal-to-noise ratio of the simulated flight data (optional, default = 10, set to -1 for no noise).
%      lai = aerodynamic increment flag (optional):
%            = 0 to exclude aerodynamic increments (default)
%            = 1 to include linear model errors and bias errors
%            = 2 to include nonlinear model errors and bias errors
%    lplot = plot flag (optional):
%            = 0 for no plots (default)
%            = 1 for plots
%
%  Output:
%
%    fdata = flight data array in standard configuration.
%        t = time vector.
%

%
%    Calls:
%      mksqw.m
%      gen_f16_model.m
%      ac_sim.m
%      buzz.m
%      f16_fltdatsel.m
%      f16_fds_init.m
%      plotfdata.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      11 Apr 2010 - Created and debugged, EAM.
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
%  Input check.
%
if nargin < 5 || isempty(lplot)
  lplot=0;
end
%
if nargin < 4 || isempty(lai)
  lai=0;
end
%
if nargin < 3 || isempty(snr)
  snr=10;
end
if snr <= 0
  snr=-1;
end
%
if nargin < 2 || isempty(t) || isempty(up)
  dt=0.02;
  T=10;
  amp=1;
%
%  Stabilator.
%
  tpulse=T/10;
  npulse=[1,1];
  tdelay=tpulse;
  [up1,t] = mksqw(-amp,tpulse,npulse,tdelay,dt,T);
%
%  Rudder.
%
  tdelay=4*tpulse;
  up3 = mksqw(amp,tpulse,npulse,tdelay,dt,T);
%
%  Aileron.
%
  tdelay=7*tpulse;
  tpulse=T/20;
  up2 = mksqw(-amp,tpulse,npulse,tdelay,dt,T);
%
%  No perturbation input on the throttle.
%
  up=[zeros(length(t),1),up1,up2,up3];
end
%
%  F-16 constants and mass properties. 
%
c=f16_props;
%
%  Aerodynamic increments from f16_aero_inc.m
%  are included when c.lai exists. 
%
c.lai=lai;
%
%  Load the F-16 data tables and trim the aircraft. 
%
gen_f16_model;
%
%  Generate the input.
%
npts=length(t);
if ~exist('u','var')
  u=ones(npts,1)*u0' + up;
end
%
%  Run the nonlinear simulation in batch mode, 
%  with option for various aerodynamic increments.
%
[y,x]=ac_sim(u,t,x0,c);
%
%  Add white Gaussian noise to the outputs.  
%
if snr > 0
  z=buzz(y,1/snr,1);
else
  z=y;
end
%
%  Put data in standard SIDPAC format.
%
fdata = f16_fltdatsel(z,u,t,c);
fds=f16_fds_init;
fds.t=t;
fds.fdata=fdata;
%
%  Make plots when lplot=1.
%
if lplot==1
%
%  Set up the figure window.
%
  figure('Units','normalized',...
         'Position',[0.1531, 0.1975, 0.8445, 0.6737],...
         'Color',[0.8 0.8 0.8],'NumberTitle','off','ToolBar','none',...
         'Name','F-16 Simulated Flight Data '),
%
%  Plot the simulated flight data. 
%
  plotfdata(fds,[2,3,4,5,6,7,14,15,16],3);
  fprintf('\n\n The figure shows simulated flight data for '),
  fprintf('\n the F-16 flight test maneuver. \n\n'),
end
return
