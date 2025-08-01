%
%  FREQ_SAMPLING_DEMO  Demonstrates frequency sampling and resolution. 
%
%  Usage: freq_sampling_demo;
%
%  Description:
%
%    Demonstrates frequency sampling and resolution  
%    using the finite Fourier transform.  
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
%      afis.m
%      fint.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      03 Nov 2017 - Created and debugged, EAM. 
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
fprintf('\n\n Frequency Sampling Demonstration ')
%
%  Time vector.
%
dt=0.02;
fs=round(1/dt);
fn=fs/2;
T=20;
t=[0:dt:T]';
%
%  Sinusoidal time series.
%
fo=10/T;
wo=2*pi*fo;
A=1.0;
x=A*sin(wo*t);
%
%  Ti is the time for the comparisons.
%
Ti=20;
ti=[1:round(Ti/dt)+1]';
npts=length(ti);
%
%  Plot the time series data. 
%
figure(1),sid_plot_setup,
plot(t(ti),x(ti),'LineWidth',1.5),grid on,
ylabel('time series data'),xlabel('time (s)'),
fprintf('\n\n The plot shows a sinusoidal time series with known spectral content. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Analysis frequencies for fint.m.
%
df=1/T;
fmax=1;
f=[df:df:fmax]';
M=length(f);
w=2*pi*f;
X=fint(x(ti),t(ti),w);
%
%  Analytic solution on a fine frequency grid.
%
fa=[1/T:0.001:fmax]';
wa=2*pi*fa;
[Xa,fa]=afis(A,wo,t,wa);
%
%  Plot analytic solution and the numerical solution.
%
figure(2),sid_plot_setup,
set(gcf,'Position',[0.5620 0.4778 0.4328 0.4481]),
plot(fa,abs(Xa(ti(end),:)),'LineWidth',1.5),grid on,hold on,
plot(f,abs(X),'rx','LineWidth',1.5),
ylabel('| Fourier transform |'),xlabel('frequency (Hz)'),hold off,
% legend('true','\Delta{\itf} = 1 / {\itT } Hz'),
legend('true',['\Delta{\itf} = ',num2str(df),' Hz']),
%
%  Parseval's theorem check.
%
fprintf('\n\n Parseval theorem check: \n\n'),
fprintf(' Time domain: %f \n',(x(ti)'*x(ti))*dt/npts),
fprintf(' Frequency domain: %f \n',2*(X'*X)*df/npts),
fprintf('\n\n Frequency sampling at harmonic frequencies 2*pi*k/T. '),
fprintf('\n\n Now sample with shifted frequencies. '),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Shifted frequency sampling.
%
dfs=0.02;
fs=[df+dfs:df:fmax]';
ws=2*pi*fs;
Xs=fint(x(ti),t(ti),ws);
%
%  Plot analytic solution and the numerical solution, 
%  including shifted frequency sampling.
%
figure(3),sid_plot_setup,
set(gcf,'Position',[0.5620 0.4678 0.4328 0.4481]),
plot(fa,abs(Xa(ti(end),:)),'LineWidth',1.5),grid on,hold on,
plot(f,abs(X),'rx','LineWidth',1.5),
plot(fs,abs(Xs),'go','LineWidth',1.5),
ylabel('| Fourier transform |'),xlabel('frequency (Hz)'),hold off,
% legend('true','\Delta{\itf} = 1/{\itT } Hz',...
%        ['\Delta{\itf} = 1/{\itT } Hz shifted by ',num2str(dfs),' Hz']),
legend('true',['\Delta{\itf} = ',num2str(df),' Hz'],...
       ['\Delta{\itf} = ',num2str(df),' Hz shifted by ',num2str(dfs),' Hz']),
fprintf('\n\n\n Shifted analysis frequencies sample the same underlying'),
fprintf('\n frequency-domain characteristic, but at different points. '),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  High-resolution frequency sampling.
%
dfh=1/(3*pi*T);
fh=[dfh:dfh:fmax]';
wh=2*pi*fh;
Xh=fint(x(ti),t(ti),wh);
%
%  Plot analytic solution and the numerical solution, 
%  including shifted frequency sampling.
%
figure(4),sid_plot_setup,
set(gcf,'Position',[0.5620 0.4678 0.4328 0.4481]),
plot(fa,abs(Xa(ti(end),:)),'LineWidth',1.5),grid on,hold on,
plot(fh,abs(Xh),'rx','LineWidth',1.5),
ylabel('| Fourier transform |'),xlabel('frequency (Hz)'),hold off,
% legend('true','\Delta{\itf} = 1 / ( 3\pi{\itT }) Hz'),
legend('true',['\Delta{\itf} = ',num2str(dfh),' Hz']),
fprintf('\n\n\n High-resolution analysis frequencies can be used to '),
fprintf('\n accurately sample the same underlying frequency-domain characteristic. '),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Sample frequency-domain characteristic at an earlier time, 
%  but using the original harmonic frequency sampling points.
%
%  Tc is the time for the comparisons.
%
Tc=13.0;
tc=[1:round(Tc/dt)+1]';
Xc=fint(x(tc),t(tc),w);
%
%  Plot analytic solution and the numerical solution.
%
figure(5),sid_plot_setup,
set(gcf,'Position',[0.5620 0.4578 0.4328 0.4481]),
plot(fa,abs(Xa(tc(end),:)),'LineWidth',1.5),grid on,hold on,
plot(f,abs(Xc),'rx','LineWidth',1.5),
ylabel('| Fourier transform |'),xlabel('frequency (Hz)'),hold off,
% legend('true',['\Delta{\itf} = 1 / {\itT } Hz at ',num2str(Tc),' s']),
legend('true',['\Delta{\itf} = ',num2str(df),' Hz at ',num2str(Tc),' s']),
fprintf('\n\n\n Sampling with the original harmonic frequencies at an earlier time '),
fprintf('\n is analogous to sampling with different frequencies at the end time. '),
fprintf('\n\n End of Demonstration \n\n'),
return
