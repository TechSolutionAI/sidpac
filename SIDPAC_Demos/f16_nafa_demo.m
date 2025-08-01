%
%  F16_NAFA_DEMO  Demonstrates modeling without air flow angle data. 
%
%  Usage: f16_nafa_demo;
%
%  Description:
%
%    Demonstrates equation-error modeling in the frequency domain
%    without air flow angle data using the F-16 nonlinear aircraft simulation.  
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
%      f16_fltdatsel.m
%      ab_recon.m
%      smoo.m
%      deriv.m
%      compfmc.m
%      rtpid.m
%      lnze_aero.m
%      sid_plot_setup.m
%      plotpest.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     22 Dec  2009 - Created and debugged, EAM.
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
%  Load simulated F-16 flight data.
%
% load 'f16_05A_3-axis_doublet_data.mat'
load 'f16_nafa_demo_data.mat'
%
%  Constants.
%
g=32.174;
d2r=pi/180;
npts=length(t);
%
%  Frequency vector.
%
df=0.05;
fmin=0.1;fmax=3.0;
f=[fmin:df:fmax]';
w=2*pi*f;
nw=length(w);
%
%  Number of Monte Carlo runs.
%
nloops=25;
%
%  Aerodynamic modeling.
%
indxX=[4,72,14];
indxY=[3,71,73,15,16];
indxZ=[4,72,14];
indx1=[3,71,73,15,16];
indxm=[4,72,14];
indxn=[3,71,73,15,16];
%
%  Initialize arrays to save results.
%
pXh=zeros(nloops,length(indxX));
pYh=zeros(nloops,length(indxY));
pZh=zeros(nloops,length(indxZ));
p1h=zeros(nloops,length(indx1));
pmh=zeros(nloops,length(indxm));
pnh=zeros(nloops,length(indxn));
%
serrXh=zeros(nloops,length(indxX));
serrYh=zeros(nloops,length(indxY));
serrZh=zeros(nloops,length(indxZ));
serr1h=zeros(nloops,length(indx1));
serrmh=zeros(nloops,length(indxm));
serrnh=zeros(nloops,length(indxn));
%
pXrh=zeros(nloops,length(indxX));
pYrh=zeros(nloops,length(indxY));
pZrh=zeros(nloops,length(indxZ));
p1rh=zeros(nloops,length(indx1));
pmrh=zeros(nloops,length(indxm));
pnrh=zeros(nloops,length(indxn));
%
serrXrh=zeros(nloops,length(indxX));
serrYrh=zeros(nloops,length(indxY));
serrZrh=zeros(nloops,length(indxZ));
serr1rh=zeros(nloops,length(indx1));
serrmrh=zeros(nloops,length(indxm));
serrnrh=zeros(nloops,length(indxn));
%
%  Plot the flight data.
%
figure(1),
sid_plot_setup,
set(gcf,'Name','F-16 Simulated Flight Data','Position',[0.4729 0.0567 0.5229 0.8808]),
plotfdata(fds,[2,3,4,5,6,7,13,15,14,16],2);
axes=get(gcf,'Children');
% set(axes(5),'YLim',[-6 6]);set(axes(5),'YTick',[-6:2:6]);
set(axes(7),'YLim',[-40 40]);
set(axes(9),'YLim',[-4 4]);
fprintf('\n\n The figure shows F-16 simulated flight data ')
fprintf('\n for a three-axis flight test maneuver at a ')
fprintf('\n reference flight condition of 5 deg angle of attack. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
fprintf('\n\n Estimate stability and control derivatives for repeated runs ')
fprintf('\n with different noise sequences each time, and compare results ')
fprintf('\n using reconstructed air flow angle data and using measured ')
fprintf('\n air flow angle data. ')
fprintf('\n\n Press any key to continue ...'),pause,
fprintf('\n\n Working ... ')
%
%  Start of Monte Carlo loop.
%
%  Generate data with new instrument biases and noise sequences.  
%
for k=1:nloops,
%
%  Report progress every 5 loops.
%
  if mods(k,5)==0
    fprintf('\n\n loop number %i ',k),
  end
%
%  Add Gaussian white noise and arrange the data in SIDPAC format.
%
  [fdata,t]=f16_fltdatsel(yo,u,t,c);
%
%  Add bias to angular rates and translational accelerations.
%
  wbr=0.01;
  wb=(-wbr/2 + rand(3,1)*wbr)/d2r;
  fdata(:,5)=fdata(:,5) + wb(1);
  fdata(:,6)=fdata(:,6) + wb(2);
  fdata(:,7)=fdata(:,7) + wb(3);
%
  abr=0.5;
  ab=(-abr/2 + rand(3,1)*abr)/g;
  fdata(:,11)=fdata(:,11) + ab(1);
  fdata(:,12)=fdata(:,12) + ab(2);
  fdata(:,13)=fdata(:,13) + ab(3);
%
%  Smooth the angular rates.
%
  fco=2.0;
  [ws,fco,wrr]=smoo(fdata(:,[5:7]),t,fco,0,-1,0,0);
%
%  Numerically compute the angular accelerations.
%
  wsd=deriv(ws,dt);
  fdata(:,[42:44])=wsd;
%
%  Calculate aerodynamic moment coefficients.
%
  fdata=compfmc(fdata);
  fds.t=t;
  fds.fdata=fdata;
%
  CX=fdata(:,61);
  CY=fdata(:,62);
  CZ=fdata(:,63);
%
  C1=fdata(:,64);
  Cm=fdata(:,65);
  Cn=fdata(:,66);
%
%
%  Measured flow angle data.
%
%  Real-time paramter estimation, run in batch mode.
%
%  Change regressor units from deg to rad, if necessary.
%
%  CX
%
  xX=fdata(:,indxX);
  for j=1:length(indxX),
    if ~isempty(strfind(char(fds.varunits(indxX(j))),'deg'))
      xX(:,j)=xX(:,j)*d2r;
    end
  end
%
%  Apply high-pass filtering to the data to detrend the data.
%
  xXd=fdfilt(xX,1/(2*T),dt,1);
  CXd=fdfilt(CX,1/(2*T),dt,1);
%
%  Real-time parameter estimation applied in batch mode. 
%
  [yX,pX,crbX,s2X,phX,thX,sehX]=rtpid(xXd,CXd,t,w);
  serrX=sqrt(diag(crbX));
  perrX=100*serrX./abs(pX);
  pXh(k,:)=pX';
  serrXh(k,:)=serrX';
%
%  CY
%
  xY=fdata(:,indxY);
  for j=1:length(indxY),
    if ~isempty(strfind(char(fds.varunits(indxY(j))),'deg'))
      xY(:,j)=xY(:,j)*d2r;
    end
  end
  xYd=fdfilt(xY,1/(2*T),dt,1);
  CYd=fdfilt(CY,1/(2*T),dt,1);
  [yY,pY,crbY,s2Y,phY,thY,sehY,s2hY,XhY,ZhY,fY]=rtpid(xYd,CYd,t,w);
  serrY=sqrt(diag(crbY));
  perrY=100*serrY./abs(pY);
  pYh(k,:)=pY';
  serrYh(k,:)=serrY';
%
%  CZ
%
  xZ=fdata(:,indxZ);
  for j=1:length(indxZ),
    if ~isempty(strfind(char(fds.varunits(indxZ(j))),'deg'))
      xZ(:,j)=xZ(:,j)*d2r;
    end
  end
  xZd=fdfilt(xZ,1/(2*T),dt,1);
  CZd=fdfilt(CZ,1/(2*T),dt,1);
  [yZ,pZ,crbZ,s2Z,phZ,thZ,sehZ,s2hZ,XhZ,ZhZ,fZ]=rtpid(xZd,CZd,t,w);
  serrZ=sqrt(diag(crbZ));
  perrZ=100*serrZ./abs(pZ);
  pZh(k,:)=pZ';
  serrZh(k,:)=serrZ';
%
%  C1
%
  x1=fdata(:,indx1);
  for j=1:length(indx1),
    if ~isempty(strfind(char(fds.varunits(indx1(j))),'deg'))
      x1(:,j)=x1(:,j)*d2r;
    end
  end
  x1d=fdfilt(x1,1/(2*T),dt,1);
  C1d=fdfilt(C1,1/(2*T),dt,1);
  [y1,p1,crb1,s21,ph1,th1,seh1]=rtpid(x1d,C1d,t,w);
  serr1=sqrt(diag(crb1));
  perr1=100*serr1./abs(p1);
  p1h(k,:)=p1';
  serr1h(k,:)=serr1';
%
%  Cm
%
  xm=fdata(:,indxm);
  for j=1:length(indxm),
    if ~isempty(strfind(char(fds.varunits(indxm(j))),'deg'))
      xm(:,j)=xm(:,j)*d2r;
    end
  end
  xmd=fdfilt(xm,1/(2*T),dt,1);
  Cmd=fdfilt(Cm,1/(2*T),dt,1);
  [ym,pm,crbm,s2m,phm,thm,sehm]=rtpid(xmd,Cmd,t,w);
  serrm=sqrt(diag(crbm));
  perrm=100*serrm./abs(pm);
  pmh(k,:)=pm';
  serrmh(k,:)=serrm';
%
%  Cn
%
  xn=fdata(:,indxn);
  for j=1:length(indxn),
    if ~isempty(strfind(char(fds.varunits(indxn(j))),'deg'))
      xn(:,j)=xn(:,j)*d2r;
    end
  end
  xnd=fdfilt(xn,1/(2*T),dt,1);
  Cnd=fdfilt(Cn,1/(2*T),dt,1);
  [yn,pn,crbn,s2n,phn,thn,sehn]=rtpid(xnd,Cnd,t,w);
  serrn=sqrt(diag(crbn));
  perrn=100*serrn./abs(pn);
  pnh(k,:)=pn';
  serrnh(k,:)=serrn';
%
%
%  Reconsructed flow angle data.  
%
%  Repeat the data analysis and modeling, this 
%  time using reconstructed beta and alpha.  
%
%  Reconstruct beta and alpha from other measurements.
%
  [alpha,beta] = ab_recon(fdata,t);
  betam=fdata(:,3);
  alpham=fdata(:,4);
  fdata(:,3)=beta;
  fdata(:,4)=alpha;
%
%  Model parameter estimates using 
%  reconstructed beta and alpha.  
%
%  CX
%
  xXr=fdata(:,indxX);
  for j=1:length(indxX),
    if ~isempty(strfind(char(fds.varunits(indxX(j))),'deg'))
      xXr(:,j)=xXr(:,j)*d2r;
    end
  end
  xXrd=fdfilt(xXr,1/(2*T),dt,1);
  CXd=fdfilt(CX,1/(2*T),dt,1);
  [yXr,pXr,crbXr,s2Xr,phXr,thXr,sehXr]=rtpid(xXrd,CXd,t,w);
  serrXr=sqrt(diag(crbXr));
  perrXr=100*serrXr./abs(pXr);
  pXrh(k,:)=pXr';
  serrXrh(k,:)=serrXr';
%
%  CY
%
  xYr=fdata(:,indxY);
  for j=1:length(indxY),
    if ~isempty(strfind(char(fds.varunits(indxY(j))),'deg'))
      xYr(:,j)=xYr(:,j)*d2r;
    end
  end
  xYrd=fdfilt(xYr,1/(2*T),dt,1);
  CYd=fdfilt(CY,1/(2*T),dt,1);
  [yYr,pYr,crbYr,s2Yr,phYr,thYr,sehYr,s2hYr,XhYr,ZhYr,fYr]=rtpid(xYrd,CYd,t,w);
  serrYr=sqrt(diag(crbYr));
  perrYr=100*serrYr./abs(pYr);
  pYrh(k,:)=pYr';
  serrYrh(k,:)=serrYr';
%
%  CZ
%
  xZr=fdata(:,indxZ);
  for j=1:length(indxZ),
    if ~isempty(strfind(char(fds.varunits(indxZ(j))),'deg'))
      xZr(:,j)=xZr(:,j)*d2r;
    end
  end
  xZrd=fdfilt(xZr,1/(2*T),dt,1);
  CZd=fdfilt(CZ,1/(2*T),dt,1);
  [yZr,pZr,crbZr,s2Zr,phZr,thZr,sehZr,s2hZr,XhZr,ZhZr,fZr]=rtpid(xZrd,CZd,t,w);
  serrZr=sqrt(diag(crbZr));
  perrZr=100*serrZr./abs(pZr);
  pZrh(k,:)=pZr';
  serrZrh(k,:)=serrZr';
%
%  C1
%
  x1r=fdata(:,indx1);
  for j=1:length(indx1),
    if ~isempty(strfind(char(fds.varunits(indx1(j))),'deg'))
      x1r(:,j)=x1r(:,j)*d2r;
    end
  end
  x1rd=fdfilt(x1r,1/(2*T),dt,1);
  C1d=fdfilt(C1,1/(2*T),dt,1);
  [y1r,p1r,crb1r,s21r,ph1r,th1r,seh1r]=rtpid(x1rd,C1d,t,w);
  serr1r=sqrt(diag(crb1r));
  perr1r=100*serr1r./abs(p1r);
  p1rh(k,:)=p1r';
  serr1rh(k,:)=serr1r';
%
%  Cm
%
  xmr=fdata(:,indxm);
  for j=1:length(indxm),
    if ~isempty(strfind(char(fds.varunits(indxm(j))),'deg'))
      xmr(:,j)=xmr(:,j)*d2r;
    end
  end
  xmrd=fdfilt(xmr,1/(2*T),dt,1);
  Cmd=fdfilt(Cm,1/(2*T),dt,1);
  [ymr,pmr,crbmr,s2mr,phmr,thmr,sehmr]=rtpid(xmrd,Cmd,t,w);
  serrmr=sqrt(diag(crbmr));
  perrmr=100*serrmr./abs(pmr);
  pmrh(k,:)=pmr';
  serrmrh(k,:)=serrmr';
%
%  Cn
%
  xnr=fdata(:,indxn);
  for j=1:length(indxn),
    if ~isempty(strfind(char(fds.varunits(indxn(j))),'deg'))
      xnr(:,j)=xnr(:,j)*d2r;
    end
  end
  xnrd=fdfilt(xnr,1/(2*T),dt,1);
  Cnd=fdfilt(Cn,1/(2*T),dt,1);
  [ynr,pnr,crbnr,s2nr,phnr,thnr,sehnr]=rtpid(xnrd,Cnd,t,w);
  serrnr=sqrt(diag(crbnr));
  perrnr=100*serrnr./abs(pnr);
  pnrh(k,:)=pnr';
  serrnrh(k,:)=serrnr';
end
%
%  Compute finite difference values for 
%  stability and control derivatives, 
%  based on the simulation database.
%
xindx=[4,72,3,71,73];
uindx=[14,15,16];
pert=max(fdata(:,[xindx,uindx]))-min(fdata(:,[xindx,uindx]));
%
%  Alpha and beta perturbations are in radians.
%
pert(1)=pert(1)*d2r;
pert(3)=pert(3)*d2r;
%
%  Compute stability and control derivatives using finite differences.
%
ix=[3,5,2,4,6];
iu=[2,3,4];
[A,B] = lnze_aero(u0,x0,c,iu,ix,pert);
%
%  Plot the longitudinal parameter estimates.
%
plon=[[mean(pXh(:,1)),mean(pXrh(:,1)),A(1,1)];...
      [mean(pZh(:,1)),mean(pZrh(:,1)),A(2,1)];...
      [mean(pmh(:,1)),mean(pmrh(:,1)),A(3,1)]];
serrlon=[[mean(serrXh(:,1)),mean(serrXrh(:,1)),0];...
         [mean(serrZh(:,1)),mean(serrZrh(:,1)),0];...
         [mean(serrmh(:,1)),mean(serrmrh(:,1)),0]];
dlon=[pXh(:,1)-plon(1,1),pZh(:,1)-plon(2,1),pmh(:,1)-plon(3,1),pXrh(:,1)-plon(1,2),pZrh(:,1)-plon(2,2),pmrh(:,1)-plon(3,2)];
stderrlon=sqrt(sum(dlon.*dlon)/(nloops-1));
stderrlon=[stderrlon(1:3)',stderrlon(4:6)'];
figure(2),sid_plot_setup,
plotpest(plon,serrlon,[],[],{'CXa';'CZa';'Cma'},{'measured','reconstructed','simulation'});
fprintf('\n\n The plot shows that angle of attack stability derivative ')
fprintf('\n estimates computed using reconstructed air flow angle data ')
fprintf('\n are accurate, but with slightly larger scatter compared to ')
fprintf('\n estimates computed using measured air flow angle data.  ')
fprintf('\n The simulation values are truth values from finite differences ')
fprintf('\n using the F-16 simulation aerodynamic database. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
plat=[[mean(pYh(:,1)),mean(pYrh(:,1)),A(4,3)];...
      [mean(p1h(:,1)),mean(p1rh(:,1)),A(5,3)];...
      [mean(pnh(:,1)),mean(pnrh(:,1)),A(6,3)]];
serrlat=[[mean(serrYh(:,1)),mean(serrYrh(:,1)),0];...
         [mean(serr1h(:,1)),mean(serr1rh(:,1)),0];...
         [mean(serrnh(:,1)),mean(serrnrh(:,1)),0]];
dlat=[pYh(:,1)-plat(1,1),p1h(:,1)-plat(2,1),pnh(:,1)-plat(3,1),pYrh(:,1)-plat(1,2),p1rh(:,1)-plat(2,2),pnrh(:,1)-plat(3,2)];
stderrlat=sqrt(sum(dlat.*dlat)/(nloops-1));
stderrlat=[stderrlat(1:3)',stderrlat(4:6)'];
figure(3),sid_plot_setup,
plotpest(plat,serrlat,[],[],{'CYb';'C1b';'Cnb'},{'measured','reconstructed','simulation'});
fprintf('\n\n The plot shows that sideslip angle stability derivative ')
fprintf('\n estimates computed using reconstructed air flow angle data ')
fprintf('\n are accurate, but with slightly larger scatter compared to ')
fprintf('\n estimates computed using measured air flow angle data.  ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Plot the time-domain and frequency-domain data 
%  using simulated flight data and reconstructed data.  
%
%  beta
%
figure(2),sid_plot_setup,
set(gcf,'Position',[0.36 0.38 0.636 0.561]);
subplot(2,2,1),plot(t,betam,t,fdata(:,3),'--','LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('{\it\beta } (deg)'),
subplot(2,2,3),plot(f,abs(squeeze(XhY(1001,1,:))),f,abs(squeeze(XhYr(1001,1,:))),'--','LineWidth',1.5),
grid on,xlabel('frequency (Hz)'),
%
%  alpha
%
subplot(2,2,2),plot(t,alpham,t,fdata(:,4),'--','LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('{\it\alpha } (deg)'),legend('measured','reconstructed'),
subplot(2,2,4),plot(f,abs(squeeze(XhZ(1001,1,:))),f,abs(squeeze(XhZr(1001,1,:))),'--','LineWidth',1.5),
grid on,xlabel('frequency (Hz)'),
fprintf('\n\n In the frequency domain, the reconstructed air flow angle data ')
fprintf('\n are nearly the same as the measured air flow angle data, ')
fprintf('\n because the bias and drift in the time domain are removed ')
fprintf('\n prior to applying the Fourier transform. ')
%
fprintf('\n\n End of Demonstration \n\n')
return
