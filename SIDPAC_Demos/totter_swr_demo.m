%
%  TOTTER_SWR_DEMO  Demonstrates stepwise regression using Twin Otter data.
%
%  Usage: totter_swr_demo;
%
%  Description:
%
%    Demonstrates flight data analysis and modeling 
%    using SIDPAC for a longitudinal flight test maneuver 
%    on the NASA Glenn Twin Otter aircraft.  This demonstation
%    is for stepwise equation-error linear regression. 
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
%      compfc.m
%      compmc.m
%      xsmep.m
%      lesq.m
%      r_colores.m
%      model_disp.m
%      swr.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      11 Jul 2002 - Created and debugged, EAM.
%      15 Jul 2015 - Updated non-dimensional quantities calculations, EAM.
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
%  Load the data file.
%
load 'totter_demo_data.mat'
%
%  Set up the figure window.
%
FgH=figure('Units','normalized','Position',[.506 .231 .504 .715],...
           'Name','SIDPAC Demonstration','NumberTitle','off','Toolbar','none');
%
%  Plot the measured inputs and outputs.
%
subplot(4,1,1), plot(t,fdata(:,14),'LineWidth',2), 
title('Twin Otter Flight Test Data','FontWeight','bold'),
grid on, ylabel('elevator  (deg)'),
subplot(4,1,2), plot(t,fdata(:,4),'LineWidth',2), 
grid on, ylabel('alpha  (deg)'), 
subplot(4,1,3), plot(t,fdata(:,6),'LineWidth',2), 
grid on, ylabel('q  (deg/s)'), 
subplot(4,1,4), plot(t,fdata(:,13),'LineWidth',2), 
grid on, ylabel('az  (g)'), xlabel('time (s)'), 
fprintf('\n\n The figure shows the measured input and outputs.')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Calculate aerodynamic force and moment coefficients.
%
fprintf('\n\n Calculate the non-dimensional ')
fprintf('\n aerodynamic force and moment ')
fprintf('\n coefficients using compfc.m and compmc.m:')
fprintf('\n\n [CX,CY,CZ,CD,CYw,CL]=compfc(fdata);')
fprintf('\n\n [Cl,Cm,Cn]=compmc(fdata);')
[CX,CY,CZ,CD,CYw,CL]=compfc(fdata);
fdata(:,[61:63])=[CX,CY,CZ];
fdata(:,[67:69])=[CD,CYw,CL];
[C1,Cm,Cn,phat,qhat,rhat,aa] = compmc(fdata);
fdata(:,[64:66])=[C1,Cm,Cn];
fdata(:,[71:73])=[phat,qhat,rhat];
fdata(:,[42:44])=aa*180/pi;
subplot(2,1,1),plot(t,CZ,'LineWidth',2),grid on,ylabel('Z Force Coefficient'),
title('Non-Dimensional Coefficients from Flight Test Data','FontWeight','bold'),
subplot(2,1,2),plot(t,Cm,'LineWidth',2),grid on,ylabel('Pitching Moment Coefficient'),xlabel('time (s)'), 
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Assemble the regressor matrix.
%
fprintf('\n\n Assemble the matrix of regressors ')
fprintf('\n for equation-error parameter estimation: ')
fprintf('\n\n alpha  (rad)'),
fprintf('\n qhat '),
fprintf('\n elevator  (rad)'),
X=[fdata(:,4)*pi/180,fdata(:,72),fdata(:,14)*pi/180];
%
%  Plot the regressors.
%
subplot(3,1,1),plot(t,X(:,1),'LineWidth',2),grid on,ylabel('alpha  (rad)'),
title('Equation-Error Regressors','FontWeight','bold'),
subplot(3,1,2),plot(t,X(:,2),'LineWidth',2),grid on,ylabel('qhat '),
subplot(3,1,3),plot(t,X(:,3),'LineWidth',2),grid on,ylabel('elevator  (rad)'),
xlabel('time (s)'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Find smoothed trim values. 
%
fprintf('\n\n Find the smoothed trim values ')
fprintf('\n from the regressors using xsmep.m:')
fprintf('\n\n X0=xsmep(X,1.0,dt);')
X0=xsmep(X,1,dt);
%
%  Plot the regressors and the smoothed trim values.
%
subplot(3,1,1),plot(t,X(:,1),'LineWidth',2),hold on,
title('Equation-Error Regressors','FontWeight','bold'),
plot(t(1),X(1,1),'r.','MarkerSize',14,'LineWidth',2), hold off,
grid on,ylabel('alpha  (rad)'),
subplot(3,1,2),plot(t,X(:,2),'LineWidth',2), hold on,
plot(t(1),X(1,2),'r.','MarkerSize',14,'LineWidth',2), hold off,
grid on,ylabel('qhat '),
subplot(3,1,3),plot(t,X(:,3),'LineWidth',2), hold on,
plot(t(1),X(1,3),'r.','MarkerSize',14,'LineWidth',2), hold off,
grid on,ylabel('elevator  (deg)'),xlabel('time (s)'),
%
%  Remove the smoothed trim values.
%
fprintf('\n\n Remove the smoothed trim values ')
fprintf('\n from the regressors using :')
fprintf('\n\n X=X-ones(size(X,1),1)*X0(1,:);')
X=X-ones(size(X,1),1)*X0(1,:);
%
%  Program lesq.m requires a constant regressor for the bias term.
%
X=[X,ones(size(X,1),1)];
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Linear regression for the Z force coefficient.
%
fprintf('\n\n Z force coefficient:')
fprintf('\n\n Estimate stability and control ')
fprintf('\n derivatives using equation-error ')
fprintf('\n linear regression program lesq.m: ')
fprintf('\n\n [yZ,pZ,crbZ,s2Z]=lesq(X,CZ);')
[yZ,pZ,crbZ,s2Z]=lesq(X,CZ);
%
%  Plot the results.
%
subplot(2,1,1),plot(t,CZ,t,yZ,'r:','LineWidth',2),grid on,
title('Equation-Error Parameter Estimation','FontWeight','bold'),
ylabel('CZ'),legend('Flight data','Regression model'),
subplot(2,1,2),plot(t,CZ-yZ,'LineWidth',1.5),grid on,
ylabel('residuals'),xlabel('time (s)'),
%
%  Compute and display the error bounds.  
%
fprintf('\n\n Compute the estimated parameter ')
fprintf('\n error bounds using r_colores.m: ')
fprintf('\n\n [crbZ,crboZ]=r_colores(X,CZ); ')
[crbZ,crboZ]=r_colores(X,CZ);
serroZ=sqrt(diag(crboZ));
serrZ=sqrt(diag(crbZ));
perrZ=100*serrZ./abs(pZ);
fprintf('\n\n Display the parameter estimation ')
fprintf('\n results using model_disp.m:')
Xlab=['alpha  (rad)   ';'qhat           ';'elevator  (rad)'];
model_disp(pZ,serrZ,[1,10,100,0],Xlab);
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Stepwise regression for the pitching moment coefficient.
%
fprintf('\n\n Pitching moment coefficient: ')
fprintf('\n\n Add a nonlinear cross term alpha*elevator ,')
fprintf('\n regressor and use stepwise regression program swr.m:')
fprintf('\n\n [ym,pm,crbm,s2m]=swr(X,Cm);')
%
%  Program swr.m adds the bias term automatically, 
%  so the constant regressor is not necessary.  Add 
%  the nonlinear cross term to the regressor matrix X.  
%
X=[X(:,[1:3]),X(:,1).*X(:,3)];
[ym,pm,crbm,s2m,Xm,pindxm]=swr(X,Cm,1);
%
%  Include only parameters for selected regressors.
%
pm=pm(pindxm);
%
%  Plot the results.
%
subplot(2,1,1),plot(t,Cm,t,ym,'r:','LineWidth',1.5),grid on,
title('Pitching Moment Coefficient','FontWeight','bold'),
ylabel('Cm'),legend('Flight data','Equation-Error model')
subplot(2,1,2),plot(t,Cm-ym,'LineWidth',1.5),grid on,
ylabel('residuals'),xlabel('time (s)'),
%
%  Compute and display the error bounds.
%
fprintf('\n\n Compute the estimated parameter ')
fprintf('\n error bounds using r_colores.m: ')
fprintf('\n\n [crbm,crbom]=r_colores(X,Cm); ')
[crbm,crbom]=r_colores(Xm,Cm);
serrom=sqrt(diag(crbom));
serrm=sqrt(diag(crbm));
perrm=100*serrm./abs(pm);
fprintf('\n\n Display the parameter estimation ')
fprintf('\n results using model_disp.m:')
model_disp(pm,serrm,[1,10,100,0],Xlab);
fprintf('\n\n End of demonstration \n\n ')
return

