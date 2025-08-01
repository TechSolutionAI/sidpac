%
%  ST_INTERP_DEMO  Demonstrates time series interpolation using the sampling theorem.
%
%  Usage: st_interp_demo;
%
%  Description:
%
%    Demonstrates time series interpolation 
%    using program intsinc.m.    
%
%  Input:
%
%    None
%
%  Output:
%
%    2D plots
%

%
%    Calls:
%      sid_plot_setup.m
%      intsinc.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      23 Feb 2012 - Created and debugged, EAM. 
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
fprintf('\n\n Sampling Theorem Interpolation Demo ')
%
%  Demonstration of interpolating using the 
%  sampling theorem to fill in data dropouts.  
%
T=20;
dt=0.02;
t=[0:dt:T]';
npts=length(t);
%
%  Generate an example signal. 
%
y=sin(2*pi*t + pi/3) - sin(2*pi*0.4*t) + sin(2*pi*0.5*t + pi/8);
%
%  Use samples at k*dt intervals to 
%  reconstruct data sampled at dt intervals.
%
k=20;
ts=t(1:k:npts);
ys=y(1:k:npts);
%
%  Plot the signal and low-rate samples.
%
sid_plot_setup;
plot(t,y,ts,ys,'x','LineWidth',1.5),grid on,
legend('signal','samples'),xlabel('time (s)'),
%
%  Interpolate using the sampling theorem.
%
yi=intsinc(ys,k*dt,t);
%
%  Plot the results.
%
plot(t,y,t,yi,'--',t,y-yi,':m',ts,ys,'xr','LineWidth',1.5),grid on,
legend('signal','interpolation','error','samples'),xlabel('time (s)'),
title('Interpolation Using the Sampling Theorem','FontAngle','italic','FontSize',12,'FontWeight','bold'),
fprintf('\n\n Use of the sampling theorem provides an excellent ')
fprintf('\n interpolation of dynamic content below 1/(2*dt), where ')
fprintf('\n dt is the sampling interval for the data. '),
fprintf('\n Note that the interpolation degrades near the endpoints'),
fprintf('\n because there is no data beyond the endpoints to help with '),
fprintf('\n the interpolation.  '),
fprintf('\n\n End of Demonstration \n\n'),
return
