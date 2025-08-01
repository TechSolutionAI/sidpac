%
%  SMOO_DEMO  Demonstrates optimal global Fourier smoothing. 
%
%  Usage: smoo_demo;
%
%  Description:
%
%    Demonstrates optimal global Fourier smoothing using smoo.m.  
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
%      smoo.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      01 Mar 2012 - Created and debugged, EAM. 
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
fprintf('\n\n Optimal Global Fourier Smoothing Demonstration ')
%
%  Load the data.
%
load 'flt_beta_250k2.mat'
%
%  Plot the measured data from a sideslip angle flow vane. 
%
sid_plot_setup,
plot(t,beta,'LineWidth',1.5),grid on,
ylabel('{\it\beta}  (deg)'),xlabel('time (s)'),
fprintf('\n\n The plot shows a time series of measured sideslip angle ')
fprintf('\n from a flow vane mounted on a wingtip boom of a fighter aircraft. ')
fprintf('\n\n Press any key to continue ... \n'),pause,
%
%  Smooth the measured data using optimal global Fourier smoothing. 
%
fprintf('\n\n Now apply the optimal global Fourier smoother. ')
fprintf('\n\n Press any key to continue ... \n'),pause,
[betas,fco,rr,snr,b,f,wf,gv,sigab,nseab] = smoo(beta,t);
fprintf('\n The measured time series is detrended by pinning the endpoints to zero, ')
fprintf('\n then reflected about the origin, to remove endpoint discontinuities ')
fprintf('\n in magnitude and slope, as shown in the upper plot.  The deterministic ')
fprintf('\n part of this time series can be represented by a Fourier sine ')
fprintf('\n series with cubic convergence, as shown in the lower plot.  ')
fprintf('\n The optimal Wiener filter can be computed and applied ')
fprintf('\n automatically to the Fourier sine series coefficients to bring ')
fprintf('\n about the separation of deterministic components and noise components ')
fprintf('\n from the measured time series.  Note the boom/wing structural response ')
fprintf('\n components near 9 Hz. ')
npts=length(t);
subplot(2,1,1),plot([-t(npts-1:-1:2);t],[-gv(npts-1:-1:2);gv]),grid on,
ylabel('{\it\beta}  reflected  (deg)'),
title('Optimal Fourier Smoothing','FontAngle','italic','FontSize',12,'FontWeight','bold'),
subplot(2,1,2),plot(f,abs(b),f,wf,'--','LineWidth',1.5),grid on,
v=axis;axis([0,round(1/(2*dt)),v(3),v(4)]),
legend('Fourier coefficients','Wiener filter'),
ylabel('|{\itb}|'),xlabel('frequency (Hz)'),
fprintf('\n\n Press any key to continue ... \n'),pause,
%
%  Plot smoothing results.
%
subplot(2,1,1),plot(t,beta),hold on,
plot(t,betas,'--','LineWidth',2,'Color',[0,0.5,0]),grid on,hold off,
ylabel('{\it\beta}  (deg)'),legend('measured','smoothed'),
title('Optimal Fourier Smoothing','FontAngle','italic','FontSize',12,'FontWeight','bold'),
subplot(2,1,2),plot(t,beta-betas,'LineWidth',1.5),grid on,
ylabel('{\it\beta - \beta_s}  (deg)'),xlabel('time (s)'),
fprintf('\n\n After the Wiener filter is applied, the inverse Fourier sine ')
fprintf('\n transform is applied, and the removed trend is restored.  ')
fprintf('\n The plot shows the excellent data smoothing results ')
fprintf('\n that can be obtained using this technique. ')
fprintf('\n\n End of Demonstration \n\n'),
return
