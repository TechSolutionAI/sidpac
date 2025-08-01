%
%  OE_NLDYN_DEMO  Demonstrates output-error parameter estimation using nonlinear dynamics.
%
%  Usage: oe_nldyn_demo;
%
%  Description:
%
%    Demonstrates lateral/directional output-error parameter estimation
%    for nonlinear dynamics implemented in nldyn.m using 
%    program oe.m and flight test data from the NASA Glenn Twin Otter aircraft.  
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
%      lat_plot.m
%      nldyn_psel.m
%      lsmep.m
%      oe.m
%      nldyn.m
%      sid_plot_setup.m
%      model_disp.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      09 Mar 2018 - Created and debugged, EAM.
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
fprintf('\n\n Output-Error Parameter Estimation Demo ')
%
%  Output-error using nonlinear equations of motion implemented in nldyn.m. 
%
load 'example_6p1_results.mat'
d2r=pi/180;
r2d=180/pi;
p6p1 = p;
serr6p1 = sqrt(diag(crb));
%
%  Plot the measured inputs and outputs.
%
lat_plot;
fprintf('\n\n The figure shows measured outputs '),
fprintf('\n and control deflections for a lateral '),
fprintf('\n maneuver to be used for modeling. '),
%
%  Customize the plots.
%
set(gcf,'Name','Nonlinear Output-Error Demonstration '),
set(get(gcf,'Children'),'XTick',[0 5 10 15 20]);
set(gcf,'Position',[0.492 0.360 0.504 0.556]);
set(get(gcf,'Children'),'FontSize',8);
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Equation-error parameter estimates are used 
%  as starting values.  
%
fprintf('\n\n Now use output-error with nonlinear dynamic ')
fprintf('\n equations to estimate lateral nondimensional ')
fprintf('\n stability and control derivatives.  ')
fprintf('\n Equation-error parameter estimates from Example 5.1 ')
fprintf('\n are used as starting values.  ')
fprintf('\n\n The output-error parameter estimation program oe.m ')
fprintf('\n will be run next using dynamic model file nldyn.m.  \n')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Select same parameters as in textbook example 6.1.
%
ipoe = [ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,...  % CX
         1, 0, 1, 0, 1, 0, 0, 0, 0, 1,...  % CY
         0, 0, 0, 0, 0, 0, 0, 0, 0, 0,...  % CZ
         1, 1, 1, 1, 1, 0, 0, 0, 0, 1,...  % C1
         0, 0, 0, 0, 0, 0, 0, 0, 0, 0,...  % Cm
         1, 1, 1, 1, 1, 0, 0, 0, 0, 1,...  % Cn
         1, 0, 0, 0, 1, 0, 0, 0, 0, 0]';   % bias
p0oe = [ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,...  % CX
         0, 0, 0, 0, 0, 0, 0, 0, 0, 0,...  % CY
         0, 0, 0, 0, 0, 0, 0, 0, 0, 0,...  % CZ
         0, 0, 0, 0, 0, 0, 0, 0, 0, 0,...  % C1
         0, 0, 0, 0, 0, 0, 0, 0, 0, 0,...  % Cm
         0, 0, 0, 0, 0, 0, 0, 0, 0, 0,...  % Cn
         0, 0, 0, 0, 0, 0, 0, 0, 0, 0]';   % bias
%
%  Select measured states to be substituted into the differential equations. 
%
%   [ vt, beta, alpha, p, q, r, phi, the, psi]    
ims=[  1,    0,     1, 0, 1, 0,   0,   1,   1];
%
%  Select measured outputs to match.
%
%   [ vt, beta, alpha, p, q, r, phi, the, psi, ax, ay, az, pdot, qdot, rdot]
imo=[  0,    1,     0, 1, 0, 1,   1,   0,   0,  0,  1,  0,    0,    0,    0];
%
%  Measured inputs and outputs.
%
u=[fdata(:,[14:16])*d2r];
z=[fdata(:,[3,5,7,8])*d2r,fdata(:,12)];
%
%  Output-error setup.
%
p0 = [pY',p1',pn',0,0]';
coe = nldyn_psel(fdata,2,p0oe,ipoe,ims,imo);
zsmep=lsmep(fdata(:,[2:10]));
x0=[zsmep(1,1),zsmep(1,[2:9])*d2r]';
%
%  Check initial output.
%
% [y,x,accel] = nldyn(p0,u,t,x0,coe);
%
%  Output-error parameter estimation.
%
tic,[y,p,crb,rr]=oe('nldyn',p0,u,t,x0,coe,z);toc,
serr=sqrt(diag(crb));
%
%  Plot the model fit to the measured outputs.
%
sid_plot_setup,
set(gcf,'Position',[0.50  0.04  0.41  0.90]),
subplot(5,1,1), plot(t,z(:,1)*r2d,t,y(:,1)*r2d,'--','LineWidth',2), 
title('Output-Error Modeling','FontWeight','bold'),
legend('data','model'),
grid on, ylabel('beta  (deg)'), 
set(gca,'XTickLabel',[]);
subplot(5,1,2), plot(t,z(:,2)*r2d,t,y(:,2)*r2d,'--','LineWidth',2), 
grid on, ylabel('p  (deg/s)'), 
set(gca,'XTickLabel',[]);
subplot(5,1,3), plot(t,z(:,3)*r2d,t,y(:,3)*r2d,'--','LineWidth',2), 
grid on, ylabel('r  (deg/s)'), 
set(gca,'XTickLabel',[]);
subplot(5,1,4), plot(t,z(:,4)*r2d,t,y(:,4)*r2d,'--','LineWidth',2), 
grid on, ylabel('phi  (deg)'), 
set(gca,'XTickLabel',[]);
subplot(5,1,5), plot(t,z(:,5),t,y(:,5),'--','LineWidth',2), 
grid on, ylabel('ay  (g)'), xlabel('time  (s)'), 
model_disp(p,serr,[],[],coe.poelab(coe.ipoe==1,:));
fprintf('\n\n The figure shows the model fit to the measured outputs. '),
fprintf('\n\n Apart from the bias parameters, the parameter estimates '),
fprintf('\n are similar to the results in textbook Example 6.1, '),
fprintf('\n which used a linear dynamic model. '),
fprintf('\n\n End of demonstration \n\n')
return
