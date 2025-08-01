%
%  F16_FDEE_DEMO  Demonstrates equation-error modeling in the frequency domain using F-16 simulation data.
%
%  Usage: f16_fdee_demo;
%
%  Description:
%
%    Demonstrates equation-error modeling in the frequency domain
%    using data from the F-16 nonlinear aircraft simulation.  
%
%  Input:
%
%    None
%
%  Output:
%
%    2D plots
%    Modeling results
%

%
%    Calls:
%      compcss.m
%      sid_plot_setup.m
%      plotfdata.m
%      fint.m
%      lesq.m
%      model_disp.m
%      damps.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Sep 2017 - Created and debugged, EAM.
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
%  Linearized F-16 simulation state-space models.
%
ix=[3,5]';
iu=2;
gen_f16_model,
Ags=A;Bgs=B;Cgs=C;Dgs=D;
Cgs(3,1)=Ags(1,1)*x0(1)/g;
Cgs(3,2)=(Ags(1,2)-1)*x0(1)/g;
Dgs(3,1)=Bgs(1,1)*x0(1)/g;
evgs=eig(Ags);
%
ix=[2,4,6,7]';
iu=[3,4]';
gen_f16_model,
Ats=A;Bts=B;Cts=C;Dts=D;
Cts(5,1)=Ats(1,1)*x0(1)/g;
Cts(5,2)=(Ats(1,2)-sin(x0(3)))*x0(1)/g;
Cts(5,3)=(Ats(1,3)+cos(x0(3)))*x0(1)/g;
Dts(5,[1:2])=Bts(1,[1:2])*x0(1)/g;
evts=eig(Ats);
%
%  Load simulated F-16 flight data.
%
load 'f16_05A_msswp_data.mat'
c=compcss(fdata);
%
%  Plot the flight data.
%
figure(1),
sid_plot_setup,
set(gcf,'Name','F-16 Simulated Flight Data','Position',[0.4729 0.0567 0.5229 0.8808]),
plotfdata(fds,[2,3,4,5,6,7,13,15,14,16],2);
axes=get(gcf,'Children');
set(axes(3),'YLim',[-2 2]);
set(axes(5),'YLim',[-4 4]);
set(axes(7),'YLim',[-10 10]);
fprintf('\n\n The figure shows F-16 simulated flight data ')
fprintf('\n for a three-axis optimized multi-sine maneuver at a ')
fprintf('\n reference flight condition of 5 deg angle of attack. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Inspect the frequency content of the inputs. 
%
fprintf('\n\n Inspect the frequency content of the inputs ')
fprintf('\n to determine the analysis frequencies. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
t=fds.t;
fdata=fds.fdata;
%
%  Inspect all the way up to the Nyquist frequency.
%
T=max(t);
dt=1/round(1/(t(2)-t(1)));
fn=1/(2*dt);
f=[1/T:0.02:fn]';
w=2*pi*f;
u=detrend(fdata(:,[14:16])*d2r);
U=fint(u,t,w);
sid_plot_setup,
plot(f,abs(U),'LineWidth',1.5),grid on,
legend('stab','ail','rdr'),
ylabel('Fourier transform magnitude'),
xlabel('frequency (Hz)'),
fprintf('\n\n Press any key to continue ...'),pause,
fprintf('\n\n The same plot, zoomed in to [0,3] Hz. '),
v=axis;axis([0 3 v(3) v(4)]);
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Transform the data into the frequency domain.
%
fprintf('\n\n Use a fine frequency resolution of 0.02 Hz, '),
fprintf('\n starting at 2/T and going up to 2 Hz, and '),
fprintf('\n transform the data into the frequency domain. '),
fprintf('\n Then estimate the non-dimensional aerodynamic '),
fprintf('\n parameters for the longitudinal dynamic model. '),
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Define the analysis frequencies.
%
fmin=2/T;
df=0.02;
fmax=2.0;
f=[fmin:df:fmax]';
w=2*pi*f;
%
%  Compute non-dimensional aerodynamic force and moment coefficients.
%
fdata=compfmc(fdata);
%
%
%  Longitudinal analysis.
%
%  Transform the longitudinal non-dimensional aerodynamic coefficient data.
%
zg=detrend(fdata(:,[63,65]));
Zg=fint(zg,t,w);
%
%  Transform the longitudinal regressor data.
%
xg=[detrend([fdata(:,4)*d2r,fdata(:,72)]),u(:,1)];
Xg=fint(xg,t,w);
%
%  Compute equation-error parameter estimates in the frequency domain.
%
[YZ,pZ,crbZ,s2Z] = lesq(Xg,Zg(:,1));
[Ym,pm,crbm,s2m] = lesq(Xg,Zg(:,2));
pg=[pZ;pm];
serrg=[sqrt(diag(crbZ));sqrt(diag(crbm))];
%
%  Display the results.
%
pgnames={'CZa';'CZq';'CZds';'Cma';'Cmq';'Cmds'};
model_disp(pg,serrg,[],[],pgnames);
%
%  Plot the model fit to the flight data in the frequency domain.
%
figure(2),
sid_plot_setup,
%
%  CZ
%
subplot(2,2,1),
plot(f,abs(Zg(:,1)),f,abs(YZ),'--','LineWidth',1.5),grid on,
ylabel('|CZ|'),legend('data','model'),
subplot(2,2,3),
plot(f,abs(Zg(:,1))-abs(YZ),'LineWidth',1.5),grid on,
ylabel('CZ residuals'),xlabel('frequency (Hz)')
%
%  Cm
%
subplot(2,2,2),
plot(f,abs(Zg(:,2)),f,abs(Ym),'--','LineWidth',1.5),grid on,
ylabel('|Cm|'),legend('data','model'),
subplot(2,2,4),
plot(f,abs(Zg(:,2))-abs(Ym),'LineWidth',1.5),grid on,
ylabel('Cm residuals'),xlabel('frequency (Hz)')
fprintf('\n\n The figure shows the model fit to the flight data '),
fprintf('\n in the frequency domain for the modeling results shown above. '),
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Assemble the system matrices for the longitudinal short period dynamics. 
%
fprintf('\n\n Assemble the system matrices for the longitudinal short period dynamics. '),
fprintf('\n\n Press any key to continue ...'),pause,
%
Ag=zeros(2,2);
Bg=zeros(2,1);
Cg=[eye(2,2);zeros(1,2)];
Dg=zeros(3,1);
%
%  Dimensionalizing constants.  
%
k1=c.qs/(c.mass*c.vo);
k2=c.qsc*c.ci(7);
%
Ag(1,1)=k1*pZ(1);
Ag(1,2)=1.0 + k1*pZ(2)*c.c2v;
Bg(1,1)=k1*pZ(3);
%
Ag(2,1)=k2*pm(1);
Ag(2,2)=k2*pm(2)*c.c2v;
Bg(2,1)=k2*pm(3);
%
Cg(3,1)=c.vog*k1*pZ(1);
Cg(3,2)=c.vog*k1*pZ(2)*c.c2v;
Dg(3,1)=c.vog*k1*pZ(3);
%
[wng,zetag]=damps(Ag);
evg=eig(Ag);
%
%  Eigenvalue comparison plot.
%
if exist('evgs','var')
  figure(3),
  sid_plot_setup;
  plot(real(evgs),imag(evgs),'xr','LineWidth',2,'MarkerSize',10),
  axis([floor(min(real(evgs)))-3 ceil(max(real(evgs)))+1 floor(min(imag(evgs)))-2 ceil(max(imag(evgs)))+2]),
  grid on,hold on,
  plot(real(evg),imag(evg),'db','LineWidth',2,'MarkerSize',6),
  legend('simulation database','identified from flight data'),
  title('Longitudinal Eigenvalues in the Complex Plane','FontSize',10,'FontAngle','Italic','FontWeight','bold'),
  xlabel('Real'),ylabel('Imag'),
  hold off,
end
fprintf('\n\n Press any key to continue ...'),pause,
%
%
%  Lateral analysis.
%
fprintf('\n\n Now repeat the process for the lateral dynamics. '),
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Transform the lateral non-dimensional aerodynamic coefficient data.
%
zt=detrend(fdata(:,[62,64,66]));
Zt=fint(zt,t,w);
%
%  Transform the lateral regressor data.
%
xt=[detrend([fdata(:,3)*d2r,fdata(:,[71,73])]),u(:,[2:3])];
Xt=fint(xt,t,w);
%
%  Compute equation-error parameter estimates in the frequency domain.
%
[YY,pY,crbY,s2Y] = lesq(Xt,Zt(:,1));
[Y1,p1,crb1,s21] = lesq(Xt,Zt(:,2));
[Yn,pn,crbn,s2n] = lesq(Xt,Zt(:,3));
pt=[pY;p1;pn];
serrt=[sqrt(diag(crbY));sqrt(diag(crb1));sqrt(diag(crbn))];
%
%  Display the results.
%
ptnames={'CYb';'CYp';'CYr';'CYda';'CYdr';'C1b';'C1p';'C1r';'C1da';'C1dr';'Cnb';'Cnp';'Cnr';'Cnda';'Cndr'};
model_disp(pt,serrt,[],[],ptnames);
%
%  Plot the model fit to the flight data in the frequency domain.
%
figure(4),
sid_plot_setup,
set(gcf,'Position',[ 0.2417 0.3333 0.7510 0.5648]),
%
%  CY
%
subplot(2,3,1),
plot(f,abs(Zt(:,1)),f,abs(YY),'--','LineWidth',1.5),grid on,
ylabel('|CY|'),legend('data','model'),
subplot(2,3,4),
plot(f,abs(Zt(:,1))-abs(YY),'LineWidth',1.5),grid on,
ylabel('CY residuals'),xlabel('frequency (Hz)')
%
%  C1
%
subplot(2,3,2),
plot(f,abs(Zt(:,2)),f,abs(Y1),'--','LineWidth',1.5),grid on,
ylabel('|C1|'),legend('data','model'),
subplot(2,3,5),
plot(f,abs(Zt(:,2))-abs(Y1),'LineWidth',1.5),grid on,
ylabel('C1 residuals'),xlabel('frequency (Hz)')
%
%  Cn
%
subplot(2,3,3),
plot(f,abs(Zt(:,3)),f,abs(Yn),'--','LineWidth',1.5),grid on,
ylabel('|Cn|'),legend('data','model'),
subplot(2,3,6),
plot(f,abs(Zt(:,3))-abs(Yn),'LineWidth',1.5),grid on,
ylabel('Cn residuals'),xlabel('frequency (Hz)')
fprintf('\n\n The figure shows the model fit to the flight data '),
fprintf('\n in the frequency domain for the modeling results shown above. '),
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Assemble the system matrices for the lateral dynamics. 
%
fprintf('\n\n Assemble the system matrices for the lateral dynamics. '),
fprintf('\n\n Press any key to continue ...'),pause,
%
At=zeros(4,4);
Bt=zeros(4,2);
Ct=[eye(4,4);zeros(1,4)];
Dt=zeros(5,2);
%
%  Dimensionalizing constant.  
%
k1=c.qs/(c.mass*c.vo);
%
At(1,1)=k1*pY(1);
At(1,2)=k1*pY(2)*c.b2v + c.sa;
At(1,3)=k1*pY(3)*c.b2v - c.ca;
At(1,4)=c.dgdp;
Bt(1,1)=k1*pY(4);
Bt(1,2)=k1*pY(5);
%
At(2,1)=c.qsb*p1(1);
At(2,2)=c.qsb*p1(2)*c.b2v;
At(2,3)=c.qsb*p1(3)*c.b2v;
Bt(2,1)=c.qsb*p1(4);
Bt(2,2)=c.qsb*p1(5);
%
At(3,1)=c.qsb*pn(1);
At(3,2)=c.qsb*pn(2)*c.b2v;
At(3,3)=c.qsb*pn(3)*c.b2v;
Bt(3,1)=c.qsb*pn(4);
Bt(3,2)=c.qsb*pn(5);
%
At(4,2)=1.0;
At(4,3)=c.tt;
%
Ct(5,1)=c.vog*k1*pY(1);
Ct(5,2)=c.vog*k1*pY(2)*c.b2v;
Ct(5,3)=c.vog*k1*pY(3)*c.b2v;
Dt(5,1)=c.vog*k1*pY(4);
Dt(5,2)=c.vog*k1*pY(5);
%
%  Isolate state derivatives for p and r
%  on the left-hand side.  
%
Ato=At;
At(2,:)=c.ci(3)*Ato(2,:)+c.ci(4)*Ato(3,:);
At(3,:)=c.ci(4)*Ato(2,:)+c.ci(9)*Ato(3,:);
Bto=Bt;
Bt(2,:)=c.ci(3)*Bto(2,:)+c.ci(4)*Bto(3,:);
Bt(3,:)=c.ci(4)*Bto(2,:)+c.ci(9)*Bto(3,:);
%
[wnt,zetat]=damps(At);
evt=eig(At);
%
%  Eigenvalue comparison plot.
%
if exist('evts','var')
  figure(5),
  sid_plot_setup;
  plot(real(evts),imag(evts),'xr','LineWidth',2,'MarkerSize',10),
  axis([floor(min(real(evts)))-3 ceil(max(real(evts)))+1 floor(min(imag(evts)))-2 ceil(max(imag(evts)))+2]),
  grid on,hold on,
  plot(real(evt),imag(evt),'db','LineWidth',2,'MarkerSize',6),
  legend('simulation database','identified from flight data'),
  title('Lateral Eigenvalues in the Complex Plane','FontSize',10,'FontAngle','Italic','FontWeight','bold'),
  xlabel('Real'),ylabel('Imag'),
  hold off,
end
%
%  Save results.
%
save 'f16_fdee_demo_results.mat'
fprintf(['\n\n Results saved in: f16_fdee_demo_results.mat ']),
%
fprintf('\n\n End of Demonstration \n\n')
return
