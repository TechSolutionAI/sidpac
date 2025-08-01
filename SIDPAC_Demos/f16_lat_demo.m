%
%  F16_LAT_DEMO  Demonstrates F-16 nonlinear simulation lateral dynamics.
%
%  Usage: f16_lat_demo;
%
%  Description:
%
%    Demonstrates the F-16 aircraft nonlinear simulation
%    lateral dynamics.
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
%      02 Mar 2012 - Created and debugged, EAM.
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
fprintf('\n\n First, trim the F-16 and find a linear lateral ')
fprintf('\n model using finite differences.  ')
fprintf('\n\n Press any key to continue ... '),pause,
clear ix iu;
lonflg=0;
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
%  Create the doublet sequence input.
%
T=20;
dt=0.025;
[uswr,t]=mksqw(1,1,[1 1],1,dt,T);
[uswa,t]=mksqw(1,0.5,[1 1],4,dt,T);
npts=length(t);
ulin=zeros(npts,2);
ulin(:,1)=uswa;
ulin(:,2)=uswr;
fprintf('\n\n The figure shows the perturbation doublet input ')
fprintf('\n applied to the rudder and aileron. ')
fprintf('\n Throttle and stabilator are held constant. ')
subplot(2,1,1),plot(t,ulin(:,2),'LineWidth',2),ylabel('rudder (deg) '),grid on,
axis([0 T -2 2]),
subplot(2,1,2),plot(t,ulin(:,1),'LineWidth',2),ylabel('aileron (deg) '),xlabel('time (s)'),grid on,
axis([0 T -2 2]),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Linear model.
%
x0lin=zeros(4,1);
r2d=180/pi;
fprintf('\n\n Now integrate the linearized equations of motion, and')
fprintf('\n plot the responses, which are perturbation quantities. ')
fprintf('\n\n Press any key to continue ... '),pause,
ylin=lsims(A,B,C,D,ulin,t,x0lin);
set(gcf,'Position',[0.49 0.11 0.50 0.80]);
subplot(4,1,1),plot(t,ylin(:,1)*r2d,'LineWidth',2),ylabel('beta (deg)'),grid on,
title('F-16 Rudder Aileron Doublet Simulation')
subplot(4,1,2),plot(t,ylin(:,2)*r2d,'LineWidth',2),ylabel('roll rate (deg/s)'),grid on,
subplot(4,1,3),plot(t,ylin(:,3)*r2d,'LineWidth',2),ylabel('yaw rate (deg/s)'),grid on,
subplot(4,1,4),plot(t,ylin(:,4)*r2d,'LineWidth',2),ylabel('roll angle (deg)'),xlabel('time (s)'),grid on,
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Nonlinear model.
%
fprintf('\n\n Use the same rudder aileron doublet sequence input ')
fprintf('\n for the nonlinear simulation.  In this case, ')
fprintf('\n the perturbation doublet is added to the trim ')
fprintf('\n control surface deflections. ')
%
%  Input plots.
%
u=ones(npts,1)*u0';
u(:,3)=u(:,3)+uswa;
u(:,4)=u(:,4)+uswr;
set(gcf,'Position',[0.49 0.35 0.50 0.50]);
subplot(2,1,1),plot(t,u(:,4),t,ulin(:,2),'--','LineWidth',2),ylabel('rudder (deg) '),grid on,
axis([0 T -2 2]),
legend('Nonlinear','Linear'),title('F-16 Rudder Aileron Doublet Simulation')
subplot(2,1,2),plot(t,u(:,3),t,ulin(:,1),'--','LineWidth',2),ylabel('aileron (deg) '),xlabel('time (s)'),grid on,
axis([0 T -2 2]),
fprintf('\n\n Press any key to continue ... '),pause,
[y,x]=ac_sim(u,t,x0,c);
fprintf('\n\n The figure shows the responses from the linear model ')
fprintf('\n and the nonlinear simulation, plotted on the same axes. ')
%
%  Response plots.
%
set(gcf,'Position',[0.49 0.11 0.50 0.80]);
subplot(4,1,1),plot(t,y(:,2)*r2d,t,(ylin(:,1)+y(1,2))*r2d,'--','LineWidth',2),ylabel('beta (deg)'),
grid on,legend('Nonlinear','Linear'),title('F-16 Rudder Aileron Doublet Simulation')
subplot(4,1,2),plot(t,y(:,4)*r2d,t,(ylin(:,2)+y(1,4))*r2d,'--','LineWidth',2),ylabel('roll rate (deg/s)'),grid on,
subplot(4,1,3),plot(t,y(:,6)*r2d,t,(ylin(:,3)+y(1,6))*r2d,'--','LineWidth',2),ylabel('yaw rate (deg/s)'),grid on,
subplot(4,1,4),plot(t,y(:,7)*r2d,t,(ylin(:,4)+y(1,7))*r2d,'--','LineWidth',2),ylabel('roll angle (deg)'),xlabel('time (s)'),grid on,
fprintf('\n\n The linear model is an excellent representation ')
fprintf('\n of the aircraft lateral dynamics for these small ')
fprintf('\n perturbation rudder aileron inputs.  ')
fprintf('\n\n\n End of demonstration \n\n'),
return
