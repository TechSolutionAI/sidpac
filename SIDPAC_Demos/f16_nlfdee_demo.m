%
%  F16_NLFDEE_DEMO  Demonstrates nonlinear frequency-domain equation-error modeling using F-16 simulation data.
%
%  Usage: f16_nlfdee_demo;
%
%  Description:
%
%    Demonstrates nonlinear equation-error modeling in the frequency domain
%    using data from the F-16 nonlinear aircraft simulation.  
%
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

%
%    Calls:
%      fint.m
%      lesq.m
%      r_colores.m
%      model_disp.m
%      sid_plot_setup.m
%      mof.m
%      reggen.m
%      comfun.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      25 Mar 2018 - Created and debugged, EAM.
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
%  Close all figures.
%
close all;
%
%  Constants.
%
d2r=pi/180;
g=32.174;
%
%  Load longitudinal flight data at high angle of attack. 
%
load 'f16_20A_lon_nl_data.mat'
%
%  Dependent variable data.
%
z=fdata(:,63);
zlab='CZ';
%
%  Plot the flight data.
%
figure(1),sid_plot_setup,
set(gcf,'Name','F-16 Simulated Flight Data','Position',[0.4729 0.0567 0.5229 0.8808]),
subplot(4,1,1),plot(t,fdata(:,4),'LineWidth',1.5),grid on,
ylabel('{\it\alpha } (deg)')
title('F-16 Longitudinal Data','FontSize',10),
subplot(4,1,2),plot(t,fdata(:,6),'LineWidth',1.5),grid on,
ylabel('{\it{\fontname{times}q} } (deg/s)')
subplot(4,1,3),plot(t,fdata(:,14),'LineWidth',1.5),grid on,
ylabel('{\it\delta_s } (deg)')
subplot(4,1,4),plot(t,z,'LineWidth',1.5),grid on,
ylabel(zlab),xlabel('time (s)'),
fprintf('\n\n The figure shows F-16 simulated flight data at a')
fprintf('\n reference flight condition of 20 deg angle of attack. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Inspect the frequency content of the longitudinal input. 
%
fprintf('\n\n Inspect the frequency content of the stabilator input ')
fprintf('\n to determine the analysis frequencies. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Inspect all the way up to the Nyquist frequency.
%
T=max(t);
dt=1/round(1/(t(2)-t(1)));
fn=1/(2*dt);
f=[1/T:0.02:fn]';
w=2*pi*f;
u=detrend(fdata(:,14)*d2r);
U=fint(u,t,w);
sid_plot_setup,
plot(f,abs(U),'LineWidth',1.5),grid on,
legend('stabilator'),
ylabel('Fourier transform magnitude'),
xlabel('frequency (Hz)'),
fprintf('\n\n Press any key to continue ...'),pause,
fprintf('\n\n The same plot, zoomed in to [0,2] Hz. '),
v=axis;axis([0 2 v(3) v(4)]);
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Transform the data into the frequency domain.
%
fprintf('\n\n Use a frequency resolution of 0.02 Hz, '),
fprintf('\n starting at 0.1 Hz and going up to 2 Hz, and '),
fprintf('\n transform the data into the frequency domain. '),
fprintf('\n Then apply least squares in the frequency domain '),
fprintf('\n to estimate nondimensional aerodynamic parameters '),
fprintf('\n for a nonlinear CZ aerodynamic model. '),
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Define the analysis frequencies.
%
fmin=0.1;
df=0.02;
fmax=2.0;
f=[fmin:df:fmax]';
w=2*pi*f;
nw=length(w);
%
%  Transform the dependent variable data.
%
zd=detrend(z,'constant');
Z=fint(zd,t,w);
%
%  Transform the explanatory variable data. 
%
x=[fdata(:,4)*d2r,fdata(:,72),fdata(:,14)*d2r];
xd=detrend(x,'constant');
xd=[xd,xd(:,1).*xd(:,1)];
X=fint(xd,t,w);
%
%  Compute equation-error parameter estimates in the time domain.
%
[yt,pt,crbt,s2t] = lesq([xd,ones(npts,1)],z);
[crbt,crbot] = r_colores([xd,ones(npts,1)],z);
serrt = sqrt(diag(crbt));
%
%  Compute equation-error parameter estimates in the frequency domain.
%
[Y,p,crb,s2] = lesq(X,Z);
serr = sqrt(diag(crb));
%
%  Estimate the bias in the time domain.
%
[yb,pb,crbb] = lesq(ones(npts,1),z-xd*p);
%
%  Include the estimated bias and trend in the time-domain output. 
%
y = xd*p + yb;
p = [p;pb];
serr = [serr;sqrt(diag(crbb))];
%
%  Display the frequency-domain results.
%
fprintf('\n\n Frequency-domain results ')
pnames={'CZa';'CZq';'CZds';'CZa2';'CZb'};
model_disp(p,serr,[],[],pnames);
%
%  Plot the model fit to the flight data in the frequency domain.
%
figure(2),sid_plot_setup,
subplot(2,1,1),
plot(f,abs(Z),f,abs(Y),'--','LineWidth',1.5),grid on,
ylabel(['|',zlab,'|']),legend('data','model'),
subplot(2,1,2),
plot(f,abs(Z)-abs(Y),'LineWidth',1.5),grid on,
ylabel('residuals'),xlabel('frequency (Hz)'),
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Display the time-domain results.
%
fprintf('\n\n Time-domain results ')
model_disp(pt,serrt,[],[],pnames);
%
%  Plot the model fit to the flight data in the time domain.
%
figure(3),sid_plot_setup,
subplot(2,1,1),
plot(t,z,t,y,'--',t,yt,':','LineWidth',1.5),grid on,
ylabel(zlab),legend('data','frequency-domain model','time-domain model'),
subplot(2,1,2),
plot(t,z-y,'--','Color',[0,0.5,0],'LineWidth',1.5),grid on,hold on,
plot(t,z-yt,':','Color',[1.0,0,0],'LineWidth',1.5),hold off,
ylabel('residuals'),xlabel('time (s)'),
%
fprintf('\n\n The results in the tables and the plots show '),
fprintf('\n that model parameters for nonlinear terms such as '),
fprintf('\n squared angle of attack can be estimated accurately '),
fprintf('\n in either the time domain or the frequency domain. '),
fprintf('\n\n Now apply orthogonal function modeling to show that '),
fprintf('\n nonlinear model structure can be identified equally '),
fprintf('\n well in either the time domain or the frequency domain. '),
fprintf('\n In this case, the model structure is identified '),
fprintf('\n from the data, not provided as prior information. '),
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Nonlinear orthogonal function modeling in the time domain. 
%
maxord=2;
nord=[2,2,2];
[yt,pt,ipt,crbt,pset,xpt] = mof(xd(:,[1:3]),z,nord,maxord,0,1);
[crbt,crbot] = r_colores(xpt,z);
serrt = sqrt(diag(crbt));
%
%  Nonlinear orthogonal function modeling in the frequency domain. 
%
%  Nonlinear terms must be assembled in the time domain first.
%
[xnd,~,xndi]=reggen(xd(:,[1:3]),nord,maxord);
xn=[xd(:,[1:3]),xnd];
%
%  No multiplications can be done in the frequency domain,
%  so set maxord=1 and all nord elements equal to 1, 
%  to select individual nonlinear model terms indicated by the data.
%
maxord=1;
nord=ones(1,size(xn,2));
Xn=fint(xn,t,w);
[yr,p,ip,crb,pse,xp] = mof([real(Xn);imag(Xn)],[real(Z);imag(Z)],nord,maxord,0,1);
serr=sqrt(diag(crb));
%
%  Assemble the complex model output.
%
X = xp([1:nw],:) + sqrt(-1)*xp([nw+1:2*nw],:);
Y = X*p; 
%
%  Translate the ip output to the correct model term indices. 
%
for j=1:length(ip),
  n=round(log10(ip(j))-2);
  if n>=1
    ip(j)=xndi(n);
  end
end
%
%  Compute the output in the time domain.
%
y=comfun(xd(:,[1:3]),p,ip);
%
%  Include the estimated bias and trend in the time-domain output. 
%
[yb,pb,crbb] = lesq(ones(npts,1),z-y);
y = y + yb;
p = [p;pb];
serr = [serr;sqrt(diag(crbb))];
ip = [ip;0];
%
%  Sort the results.
%
pnames={'CZb';'CZa';'CZa2';'CZq';'CZds'};
[ip,sindx]=sort(ip);
p=p(sindx);
serr=serr(sindx);
%
[ipt,sindx]=sort(ipt);
pt=pt(sindx);
serrt=serrt(sindx);
%
%  Display the frequency-domain results.
%
fprintf('\n\n Frequency-domain results ')
model_disp(p,serr,ip,[],pnames);
%
%  Plot the model fit to the flight data in the frequency domain.
%
figure(4),sid_plot_setup,
subplot(2,1,1),
plot(f,abs(Z),f,abs(Y),'--','LineWidth',1.5),grid on,
title('Frequency-Domain Model Fit','FontSize',10),
ylabel(['|',zlab,'|']),legend('data','model'),
subplot(2,1,2),
plot(f,abs(Z)-abs(Y),'LineWidth',1.5),grid on,
ylabel('residuals'),xlabel('frequency (Hz)'),
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Display the time-domain results.
%
fprintf('\n\n Time-domain results ')
model_disp(pt,serrt,ipt,[],pnames);
%
%  Plot the model fit to the flight data in the time domain.
%
figure(5),sid_plot_setup,
subplot(2,1,1),
plot(t,z,t,y,'--',t,yt,':','LineWidth',1.5),grid on,
title('Time-Domain Model Fit','FontSize',10),
ylabel(zlab),legend('data','frequency-domain model','time-domain model'),
subplot(2,1,2),
plot(t,z-y,'--','Color',[0,0.5,0],'LineWidth',1.5),grid on,hold on,
plot(t,z-yt,':','Color',[1.0,0,0],'LineWidth',1.5),hold off,
ylabel('residuals'),xlabel('time (s)'),
fprintf('\n\n The results in the tables and the plots '),
fprintf('\n show that nonlinear aerodynamic model structure '),
fprintf('\n can be identified from flight data equally well '),
fprintf('\n in either the time domain or the frequency domain. '),
%
%  Save modeling results.
%
save 'f16_nlfdee_results.mat'
%
fprintf('\n\n\n End of Demonstration \n\n')
return
