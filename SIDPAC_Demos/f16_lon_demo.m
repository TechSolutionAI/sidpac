%
%  F16_LON_DEMO  Demonstrates F-16 nonlinear simulation longitudinal dynamics.
%
%  Usage: f16_lon_demo;
%
%  Description:
%
%    Demonstrates the F-16 aircraft nonlinear simulation
%    longitudinal dynamics.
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
%      gen_f16_model.m
%      ac_sim.m
%      mksqw.m
%      damps.m
%      lsims.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      26 Jun 2005 - Created and debugged, EAM.
%      23 Feb 2006 - Updated for F-16 NLS version 1.1, EAM.
%      02 Aug 2006 - Changed elevator to stabilator, EAM.
%      26 Feb 2009 - Modified for use with generic codes, EAM.
%      02 Mar 2012 - Changed name to f16_lon_demo.m, EAM.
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
fprintf('\n\n F-16 Simulation Demo ')
fprintf('\n\n First, trim the F-16 and find a linear longitudinal ')
fprintf('\n model using finite differences.  ')
fprintf('\n\n Press any key to continue ... '),pause,
clear ix iu;
gen_f16_model
format short e,
x0,
u0,
format,
A,
B,
damps(A);
%
%  Figure setup.
%
set(gcf,'Units','normalized');
set(gcf,'Position',[0.49 0.35 0.50 0.50]);
%
%  Axes setup.
%
set(get(gca,'Children'),'MarkerSize',9);
if ~isempty(get(gca,'ZTickLabel'))
  set(get(gca,'Children'),'EdgeColor','interp','FaceColor','interp');
end
%
%  Axis labels.
%
set(get(gca,'Xlabel'),'FontSize',9,'FontWeight','bold');
set(get(gca,'Ylabel'),'FontSize',9,'FontWeight','bold');
if ~isempty(get(gca,'ZTickLabel'))
  set(get(gca,'Zlabel'),'FontSize',9,'FontWeight','bold');
end
%
%  Create the doublet input.
%
T=60;
dt=0.025;
[usw,t]=mksqw(-1,1,[1 1],1,dt,T);
npts=length(t);
ulin=zeros(npts,2);
ulin(:,2)=usw;
fprintf('\n\n The figure shows the perturbation doublet input ')
fprintf('\n applied to the stabilator.  Throttle is held constant. ')
subplot(2,1,1),plot(t,ulin(:,2),'LineWidth',2),ylabel('stabilator (deg) '),grid on,
axis([0 T -2 2]),
subplot(2,1,2),plot(t,ulin(:,1),'LineWidth',2),ylabel('throttle '),xlabel('time (s)'),grid on,
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Linear model.
%
x0lin=zeros(5,1);
r2d=180/pi;
fprintf('\n\n Now integrate the linearized equations of motion, and')
fprintf('\n plot the responses, which are perturbation quantities. ')
fprintf('\n\n Press any key to continue ... '),pause,
ylin=lsims(A,B,C,D,ulin,t,x0lin);
set(gcf,'Position',[0.49 0.11 0.50 0.80]);
subplot(4,1,1),plot(t,ylin(:,1),'LineWidth',2),ylabel('airspeed (ft/s)'),grid on,
title('F-16 Stabilator Doublet Simulation')
subplot(4,1,2),plot(t,ylin(:,2)*r2d,'LineWidth',2),ylabel('alpha (deg)'),grid on,
subplot(4,1,3),plot(t,ylin(:,3)*r2d,'LineWidth',2),ylabel('pitch rate (deg/s)'),grid on,
subplot(4,1,4),plot(t,ylin(:,4)*r2d,'LineWidth',2),ylabel('pitch angle (deg)'),xlabel('time (s)'),grid on,
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Nonlinear model.
%
fprintf('\n\n Use the same stabilator doublet input ')
fprintf('\n for the nonlinear simulation.  In this case, ')
fprintf('\n the perturbation doublet is added to the trim ')
fprintf('\n stabilator deflection. ')
%
%  Input plots.
%
u=ones(npts,1)*u0';
u(:,2)=u(:,2)+usw;
set(gcf,'Position',[0.49 0.35 0.50 0.50]);
subplot(2,1,1),plot(t,u(:,2),t,ulin(:,2),':','LineWidth',2),ylabel('stabilator (deg) '),grid on,
legend('Nonlinear','Linear'),title('F-16 Stabilator Doublet Simulation')
subplot(2,1,2),plot(t,u(:,1),t,ulin(:,1),':','LineWidth',2),ylabel('Throttle '),xlabel('time (s)'),grid on,
fprintf('\n\n Press any key to continue ... '),pause,
[y,x]=ac_sim(u,t,x0,c);
fprintf('\n\n The figure shows the responses from the linear model ')
fprintf('\n and the nonlinear simulation, plotted on the same axes. ')
%
%  Response plots.
%
set(gcf,'Position',[0.49 0.11 0.50 0.80]);
subplot(4,1,1),plot(t,y(:,1)*r2d,t,(ylin(:,1)+y(1,1))*r2d,':','LineWidth',2),ylabel('airspeed (ft/s)'),
grid on,legend('Nonlinear','Linear'),title('F-16 Stabilator Doublet Simulation')
subplot(4,1,2),plot(t,y(:,3)*r2d,t,(ylin(:,2)+y(1,3))*r2d,':','LineWidth',2),ylabel('alpha (deg)'),grid on,
subplot(4,1,3),plot(t,y(:,5)*r2d,t,(ylin(:,3)+y(1,5))*r2d,':','LineWidth',2),ylabel('pitch rate (deg/s)'),grid on,
subplot(4,1,4),plot(t,y(:,8)*r2d,t,(ylin(:,4)+y(1,8))*r2d,':','LineWidth',2),ylabel('pitch angle (deg)'),xlabel('time (s)'),grid on,
fprintf('\n\n The linear model is an excellent representation ')
fprintf('\n of the aircraft longitudinal dynamics for this small ')
fprintf('\n perturbation stabilator input.  ')
fprintf('\n\n\n End of demonstration \n\n'),
return
