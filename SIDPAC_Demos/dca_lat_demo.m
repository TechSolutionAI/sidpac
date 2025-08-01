%
%  DCA_LAT_DEMO  Demonstrates lateral data compatibility analysis.
%
%  Usage: dca_lat_demo;
%
%  Description:
%
%    Demonstrates lateral/directional data compatibility  
%    analysis using program oe.m and flight test data 
%    from the NASA F-18 High Alpha Research Vehicle (HARV).  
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
%      harv2sid.m
%      dcmp_psel.m
%      oe.m
%      dcmp.m
%      sens_cor.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Jan 2001 - Created and debugged, EAM.
%      26 Aug 2012 - Updated data matrices and sensor corrections, EAM.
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
fprintf('\n\n Data Compatibility Analysis Demo ')
fprintf('\n\n Loading lateral/directional example data...')
load 'dca_lat_demo_data.mat'
[fdata,fds] = harv2sid(fdata_342l);
fprintf('\n\n For lateral/directional data compatibility analysis,')
fprintf('\n the state variables are: \n')
x_names,
fprintf('\n The output variables are: \n')
z_names,
%
%  Set up figure window.
%
FgH=figure('Units','normalized',...
           'Position',[.453 .221 .542 .685],...
           'Color',[0.8 0.8 0.8],...
           'Name','Data Compatibility Analysis',...
           'NumberTitle','off');
%
%  Axes for plotting.
%
AxH=axes('Box','on',...
         'Units','normalized',...
         'Position',[.15 .15 .9 .8],...
         'XGrid','on', 'YGrid','on');
subplot(3,1,1),plot(t,z(:,1),'LineWidth',1.5),grid on;ylabel('beta (rad)'),
title('\itMeasured Outputs','FontSize',12,'FontWeight','bold'),
subplot(3,1,2),plot(t,z(:,2),'LineWidth',1.5),grid on;ylabel('phi (rad)'),
subplot(3,1,3),plot(t,z(:,3),'LineWidth',1.5),grid on;ylabel('psi (rad)'),xlabel('time (s)'),
fprintf('\n Press any key to continue ... '),pause,
fprintf('\n\n The input variables are: \n')
u_names,
subplot(3,2,2),plot(t,u(:,4)),grid on;ylabel('p (rad/s)'),
subplot(3,2,4),plot(t,u(:,5)),grid on;ylabel('q (rad/s)'),
subplot(3,2,6),plot(t,u(:,6)),grid on;ylabel('r (rad/s)'),xlabel('time (s)'),
subplot(3,2,5),plot(t,u(:,3)),grid on;ylabel('az (ft/s2)'),xlabel('time (s)'),
subplot(3,2,3),plot(t,u(:,2)),grid on;ylabel('ay (ft/s2)'),
subplot(3,2,1),plot(t,u(:,1)),grid on;ylabel('ax (ft/s2)'),
text(0.8,1.2,'\itMeasured Inputs','Units','normalized','FontSize',12,'FontWeight','bold'),
fprintf('\n Press any key to continue ... '),pause,
fprintf('\n\n The kinematic differential equations, output ')
fprintf('\n equations, and model parameterization ')
fprintf('\n are defined in dcmp_deq.m and dcmp.m. ')
fprintf('\n The model parameterization, outputs, and ')
fprintf('\n measured states can be selected using simple')
fprintf('\n edits inside the file dcmp_psel.m, ')
fprintf('\n then running dcmp_psel.m to implement the settings ')
fprintf('\n in the cell structure cc.  An alternate method is to ')
fprintf('\n modify the cell structure cc directly.')
fprintf('\n Explanation of the settings for the variables ')
fprintf('\n can be found in dcmp_psel.m. ')
fprintf('\n\n Press any key to continue ... '),pause,
cc=dcmp_psel(fdata,2);
p0c=cc.p0c;
ipc=cc.ipc;
ims=cc.ims;
imo=cc.imo;
d2r=pi/180.;
g=32.174;
%
%  Assemble the input and output data matrices.  
%
zc=[fdata(:,2),fdata(:,3)*d2r,fdata(:,4)*d2r,...
    fdata(:,8)*d2r,fdata(:,9)*d2r,fdata(:,10)*d2r];
uc=[fdata(:,11)*g,fdata(:,12)*g,fdata(:,13)*g,...
    fdata(:,5)*d2r,fdata(:,6)*d2r,fdata(:,7)*d2r];
%
%  Find smoothed initial states 
%  from the measurements.  
%
xindx=[74, 75, 76, 8, 9, 10];
xsc=lsmep(fdata(:,xindx));
xsc(:,[4:6])=xsc(:,[4:6])*d2r;
x0c=xsc(1,:)';
fprintf('\n\n Check the mismatch between measured outputs')
fprintf('\n and computed outputs using zeros for the ')
fprintf('\n instrumentation error parameters.')
p0=p0c(ipc==1);
yc0=dcmp(p0,uc,t,x0c,cc);
%
%  Plot the results.
%
clf,
zindx=find(imo==1);
z=zc(:,zindx);
subplot(3,1,1),plot(t,z(:,1),t,yc0(:,1),'--','LineWidth',1.5),grid on;ylabel('beta (rad)'),
title('\itOutputs','FontSize',12,'FontWeight','bold'),
legend('Measured','Computed'),
subplot(3,1,2),plot(t,z(:,2),t,yc0(:,2),'--','LineWidth',1.5),grid on;ylabel('phi (rad)'),
subplot(3,1,3),plot(t,z(:,3),t,yc0(:,3),'--','LineWidth',1.5),grid on;ylabel('psi (rad)'),xlabel('time (s)'),
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n Now run the output-error program oe.m ')
fprintf('\n to estimate the selected instrumentation ')
fprintf('\n error parameters.')
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n Starting data compatibility analysis ...\n')
[yc,pc,crbc,rrc]=oe('dcmp',p0,uc,t,x0c,cc,z);
%
%  Plot the results.
%
clf,
subplot(3,1,1),plot(t,z(:,1),t,yc(:,1),'--','LineWidth',1.5),grid on;ylabel('beta (rad)'),
title('\itOutputs','FontSize',12,'FontWeight','bold'),
legend('Measured','Computed'),
subplot(3,1,2),plot(t,z(:,2),t,yc(:,2),'--','LineWidth',1.5),grid on;ylabel('phi (rad)'),
subplot(3,1,3),plot(t,z(:,3),t,yc(:,3),'--','LineWidth',1.5),grid on;ylabel('psi (rad)'),xlabel('time (s)'),
fprintf('\n\n ay bias = %8.4f  +/- %7.4f  ft/s2\n',pc(1),sqrt(crbc(1,1)))
fprintf('\n  p bias = %8.4f  +/- %7.4f  rad/s\n',pc(2),sqrt(crbc(2,2)))
fprintf('\n  r bias = %8.4f  +/- %7.4f  rad/s\n',pc(3),sqrt(crbc(3,3)))
fprintf('\n beta scale factor = %8.4f  +/- %7.4f \n',pc(4),sqrt(crbc(4,4)))
fprintf('\n  phi scale factor = %8.4f  +/- %7.4f \n',pc(5),sqrt(crbc(5,5)))
fprintf('\n  psi scale factor = %8.4f  +/- %7.4f \n',pc(6),sqrt(crbc(6,6)))
fprintf('\n\n The results above and the plots show that the ')
fprintf('\n data compatibility analysis identified reasonable ')
fprintf('\n instrumentation error parameters, and the model ')
fprintf('\n outputs match the measured outputs very well. ')
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n The measured values are corrected using ')
fprintf('\n program sens_cor.')
fprintf('\n\n The plots now show the original and corrected measured ')
fprintf('\n time histories.  The corrections are small, because')
fprintf('\n the instrumentation on this aircraft was very good.')
[zcor,ucor,fdatacor]=sens_cor(pc,uc,zc,x0c,cc,fdata);
subplot(3,1,1),plot(t,zc(:,2),t,zcor(:,2),'--'),grid on;ylabel('beta (rad)'),
title('\itMeasured Outputs','FontSize',12,'FontWeight','bold'),
legend('Measured','Corrected');
subplot(3,1,2),plot(t,zc(:,4),t,zcor(:,4),'--'),grid on;ylabel('phi (rad)'),
subplot(3,1,3),plot(t,zc(:,6),t,zcor(:,6),'--'),grid on;ylabel('psi (rad)'),xlabel('time (s)'),
fprintf('\n\n Press any key to continue ... '),pause,
subplot(3,1,1),plot(t,uc(:,2),t,ucor(:,2),'--'),grid on;ylabel('ay (ft/s2)'),
title('\itMeasured Inputs','FontSize',12,'FontWeight','bold'),
legend('Measured','Corrected');
subplot(3,1,2),plot(t,uc(:,4),t,ucor(:,4),'--'),grid on;ylabel('p (rad/s)'),
subplot(3,1,3),plot(t,uc(:,6),t,ucor(:,6),'--'),grid on;ylabel('r (rad/s)'),xlabel('time (s)'),
clear ans i xsc ca cb sa sb;
clear *H;
fprintf('\n\n End of demonstration \n\n')
return
