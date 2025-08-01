%
%  MFEST_DEMO  Demonstrates transfer function modeling using Fourier modulating functions.
%
%  Usage: mfest_demo;
%
%  Description:
%
%    Demonstrates transfer function modeling 
%    using equation-error parameter estimation 
%    with Fourier modulating functions. 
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
%      sid_plot_lines.m
%      mkmsswp.m
%      tfsim.m
%      buzz.m
%      mfest.m
%      sid_plot_setup.m
%      model_disp.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      20 Mar 2018 - Created and debugged, EAM.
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
fprintf('\n\n Transfer Function Modeling Demo ')
%
%  Transfer function parameter estimation using Fourier modulating functions. 
%
%  Load the multisine single-input data.
%
load 'msswp_10sec_input.mat'
%
%  Set up the figure window.
%
figure(1),
set(gcf,'Units','normalized','Position',[0.4677  0.3102  0.5286  0.6324],...
        'NumberTitle','off','Toolbar','none');
set(gcf,'Name','Transfer Function Modeling Demonstration '),
sid_plot_lines,
%
%  Generate the simulated data. 
%
if ~exist('u','var')
%
%  Generate optimized multi-sine input.  
%
  dt=0.02;
  nc=1;
  Tp=10;
  amp=1;
  m=1;
  fu=[2,4,6,8,10,12,14,16]'/Tp;
  fmin=min(fu);fmax=max(fu);
  [up,tp,pf,f,M,ph,pwr,ph0] = mkmsswp(amp,fmin,fmax,dt,Tp,m,fu);
end
%
%  Make maneuver length the same as the excitation length.
%
% Tp=max(tp);
% T=Tp;
% u=up;
% t=[0:dt:T]';
% npts=length(t);
%
%  Make the maneuver length longer than the excitation length,
%  to study endpoint condition effects.
%
Tp=max(tp);
T=Tp+1.5;
t=[0:dt:T]';
npts=length(t);
u=zeros(npts,1);
u(round(1/dt)+1:round((Tp+1)/dt)+1)=up;
%
%  Generate simulated transfer function output 
%  to use as modeling data. 
%
%  Second-order, 1/2 transfer function.
%
numtrue=-[0.5,1];
fn=1;
wn=2*pi*fn;
zeta=0.5;
dentrue=[1/(wn*wn),2*zeta/wn,1];
tautrue=0.0;
ptrue=[numtrue(2),numtrue(1),dentrue(2),dentrue(1)]';
%
%  Third-order, 2/3 transfer function.  
%
% numtrue=conv([2,1],[4,1]);
% fn=1.4;
% wn=2*pi*fn;
% zeta=0.3;
% dentrue=[1/(wn*wn),2*zeta/wn,1];
% dentrue=conv(dentrue,[1,1]);
% tautrue=0;
% ptrue=[numtrue(3),numtrue(2),numtrue(1),dentrue(3),dentrue(2),dentrue(1)]';
%
%  Simulate the output data.
%
%  Introduce an arbitrary offset and linear trend with time on the input. 
%
u = u - 0.23 + (0.33/T)*t;
%
%  Simulate the output.
%
ytrue=tfsim(numtrue,dentrue,tautrue,u,t);
% z=ytrue;
nselev=0.05;
z=buzz(ytrue,nselev);
%
%  Use known transfer function numerator and denominator orders.
%
nord=length(numtrue)-1;
dord=length(dentrue)-1;
%
%  Plot the input-output data.
%
plot(t,u,'--','Color',[0,0.5,0],'LineWidth',1.5),grid on,hold on,
plot(t,z,'Color',[0,0,1.0],'LineWidth',1.5),hold off,
set(gca,'YLim',[-4,4]),
xlabel('time (s)'),legend('stabilator','pitch rate'),
title('Transfer Function Input-Output Data','FontSize',10,'FontWeight','bold','FontAngle','italic'),
fprintf('\n\n The figure shows time series data that will be used for the modeling. '),
fprintf('\n The output is simulated using a known transfer function. '),
fprintf('\n Note that there are magnitude and slope discontinuities at the endpoints. '),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Identify the transfer function.
%
fprintf('\n\n Now estimate the transfer function model parameters'),
fprintf('\n using Fourier modulating functions. '),
fprintf('\n\n Press any key to continue ... '),pause,
f=[0.1:0.1:1.8]';
w=2*pi*f;
[y,num,den,p,crb,s2,zr,yr,xr,f] = mfest(u,z,t,1,2,w);
serr=sqrt(diag(crb));
%
%  Display the model parameter estimation results.
%
model_disp(p,serr,[],[],{'c0';'c1';'d1';'d2'});
for j=1:length(p),
  fprintf(' p(%i) = %6.3f +/- %6.3f    ptrue(%i) = %6.3f \n',j,p(j),2*serr(j),j,ptrue(j)),
end
fprintf('\n\n The modeling results show that the transfer function model '),
fprintf('\n parameters were estimated accurately in the frequency domain, '),
fprintf('\n model fits are good in both the time and frequency domains, '),
fprintf('\n and the parameter estimation results are correct within random error. '),
%
%  Plot modeling results in the time domain. 
%
figure(2),
sid_plot_setup,
del=0.012;
set(gcf,'Position',[0.5500 0.2467 0.4448 0.6800]),
%
subplot(2,1,1),plot(t,z,t,y,'--'),grid on,
sid_plot_lines,
legend('data','model'),
title('Time-Domain Match','FontSize',10,'FontWeight','bold','FontAngle','italic'),
v=get(gca,'Position');v(2)=v(2) + del;v(4)=v(4) + del;set(gca,'Position',v);
%
subplot(2,1,2),plot(t,z-y),grid on,
sid_plot_lines,
ylabel('residuals'),xlabel('time (s)'),
v=get(gca,'Position');v(2)=v(2) + del;v(4)=v(4) + del;set(gca,'Position',v);
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Plot modeling results in the frequency domain. 
%
figure(3),
sid_plot_setup,
set(gcf,'Position',[0.5500 0.2267 0.4380 0.6667]),
%
subplot(2,1,1),plot(f,abs(zr),'x',f,abs(yr),'o'),grid on,
sid_plot_lines,
legend('data','model'),
title('Frequency-Domain Match','FontSize',10,'FontWeight','bold','FontAngle','italic'),
%
subplot(2,1,2),plot(f,abs(zr)-abs(yr),'x'),grid on,
sid_plot_lines,
ylabel('residuals'),xlabel('frequency (Hz)'),
fprintf('\n\n End of Demonstration \n\n')
return
