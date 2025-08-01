%
%  MSSWP_CL_FRE_DEMO  Demonstrates closed-loop frequency response estimation using orthogonal optimized multisine inputs.
%
%  Usage: msswp_cl_fre_demo;
%
%  Description:
%
%    Demonstrates closed-loop frequency response estimation
%    using multiple orthogonal optimized multisine inputs. 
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
%      f16_props.m
%      gen_f16_model.m
%      damps.m
%      mkmsswp.m
%      sid_plot_setup.m
%      lsims.m
%      buzz.m
%      cmpbode.m
%      fint.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      12 Jul 2017 - Created and debugged, EAM.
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
r2d=180/pi;
%
%  F-16 short period mode model (SIDPAC), 
%  omitting airspeed, throttle input, and engine dynamics.
%
%  Make the open-loop F-16 unstable by putting the CG
%  location at 0.40*cbar.  
%
c=f16_props;
c.xcg=0.375;
iu=[2]; 
ix=[3,5]';
gen_f16_model,
%
%  Add flap control effectiveness.
%
B=[B,[-8.0e-2, -2e-4]'];
D=[D,[      0,     0]'];
A,
damps(A);
%
%  Flight condition.
%
vt0=x0(1);
alpha0=x0(3);
theta0=x0(8);
%
%  x = [alpha q]
%  u = [el flap]
%
%  Closed-loop dynamics.
%
%  Feedback gains to stabilator in pitch
%  to stabilize the aircraft.
%
Kq = -0.1*r2d;
Ka = -1.0*r2d;
K=[Ka,0;0,Kq];
Ac=A-B*K,
damps(Ac);
fprintf('\n\n Open loop F-16 short period dynamics [A,B] are unstable, '),
fprintf('\n and feedback control is used to stabilize the system [Ac,B]. '),
fprintf('\n\n Now design the orthogonal optimized multisine inputs '),
fprintf('\n for stabilator and flap. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Time step and maneuver length.
%
dt=0.02;
T=20;
%
%  Design the orthogonal optimized multisine inputs,
%  if that has not been done already.  
%
if ~exist('u','var')
%
%  Choose frequencies as fui/T in Hz, and allocate
%  the frequencies to the multiple inputs. 
%
  fui=reshape([2:17]',[2,8])';
  fu=fui/T;
  m=2;
  fmin=min(min(fu));
  fmax=max(max(fu));
  amp=[1,1]';
  [u,t,pf,f,M,ph,pwr,ph0] = mkmsswp(amp,fmin,fmax,dt,T,m,fu);
end
fprintf('\n\n\n The plot shows the designed inputs. '),
figure(1),sid_plot_setup,
set(gcf,'Position',[0.4917 0.3600 0.5042 0.5567]),
plot(t,u(:,1),t,u(:,2),'--','LineWidth',1.5),grid on,
legend('stab','flap'),xlabel('time (s)'),
fprintf('\n\n Press any key to continue ... \n\n'),pause,
fprintf('\n\n Inner product u''*u =  \n'),
u'*u, 
fprintf('\n\n which demonstrates orthogonality in the time domain.'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Now apply the inputs to the dynamic system.
%
fprintf('\n\n\n Now run the closed-loop simulation with multisine inputs.')
fprintf('\n\n Press any key to continue ... '),pause,
[y,x] = lsims(Ac,B,C,D,u,t,[0,0]',0);
%
%  Add 5 percent white Gaussian noise to the output.
%
nselev=0.05;
z=buzz(y,nselev);
%
%  Plot the output data.
%
fprintf('\n\n\n The plots show output data. '),
subplot(2,1,1),plot(t,z(:,1)*r2d,'LineWidth',1.5),grid on,ylabel('alpha (deg)'),
subplot(2,1,2),plot(t,z(:,2)*r2d,'LineWidth',1.5),grid on,ylabel('q (deg/s)'),
xlabel('time (s)'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  True system dynamics.
%
[nums,dens]=ss2tf(Ac,B,C,D,1);
[numf,denf]=ss2tf(Ac,B,C,D,2);
wt=[0.1:0.02:99]';
[magdbst,phst,wt,magst]=cmpbode(nums([1:2],:),dens,0,0,wt);
[magdbft,phft,wt,magft]=cmpbode(numf([1:2],:),denf,0,0,wt);
%
%  Frequency responses estimated from the data.
%
fprintf('\n\n\n Compute frequency responses from closed-loop data. '),
fprintf('\n\n Press any key to continue ... '),pause,
w=2*pi*f;
Zs=fint(detrend(z),t,w(:,1));
Us=fint(u(:,1),t,w(:,1));
Gs=[Zs(:,1)./Us,Zs(:,2)./Us];
%
Zf=fint(detrend(z),t,w(:,2));
Uf=fint(u(:,2),t,w(:,2));
Gf=[Zf(:,1)./Uf,Zf(:,2)./Uf];
%
magdbs=20*log10(abs(Gs));
phs=unwrap(angle(Gs))*180/pi;
magdbf=20*log10(abs(Gf));
phf=unwrap(angle(Gf))*180/pi;
%
%  Plot the frequency responses.
%
%  alpha/ds
%
figure(1),sid_plot_setup,
subplot(2,1,1),semilogx(wt,magdbst(:,1),w(:,1),magdbs(:,1),'x','LineWidth',1.5,'MarkerSize',7),grid on,
title('F-16 alpha/ds'),
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('magnitude (dB)')
legend('true','opt multisine est'),
subplot(2,1,2),semilogx(wt,phst(:,1),w(:,1),phs(:,1),'x','LineWidth',1.5,'MarkerSize',7),grid on,
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('phase (deg)'),xlabel('frequency (rad/s)'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  q/ds
%
figure(2),sid_plot_setup,
subplot(2,1,1),semilogx(wt,magdbst(:,2),w(:,1),magdbs(:,2),'x','LineWidth',1.5,'MarkerSize',7),grid on,
title('F-16 q/ds'),
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('magnitude (dB)')
legend('true','opt multisine est'),
subplot(2,1,2),semilogx(wt,phst(:,2),w(:,1),phs(:,2),'x','LineWidth',1.5,'MarkerSize',7),grid on,
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('phase (deg)'),xlabel('frequency (rad/s)'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  alpha/df
%
figure(3),sid_plot_setup,
subplot(2,1,1),semilogx(wt,magdbft(:,1),w(:,2),magdbf(:,1),'x','LineWidth',1.5,'MarkerSize',7),grid on,
title('F-16 alpha/df'),
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('magnitude (dB)')
legend('true','opt multisine est'),
subplot(2,1,2),semilogx(wt,phft(:,1),w(:,2),phf(:,1),'x','LineWidth',1.5,'MarkerSize',7),grid on,
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('phase (deg)'),xlabel('frequency (rad/s)'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  q/df
%
figure(4),sid_plot_setup,
subplot(2,1,1),semilogx(wt,magdbft(:,2),w(:,2),magdbf(:,2),'x','LineWidth',1.5,'MarkerSize',7),grid on,
title('F-16 q/df'),
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('magnitude (dB)')
legend('true','opt multisine est'),
subplot(2,1,2),semilogx(wt,phft(:,2),w(:,2),phf(:,2),'x','LineWidth',1.5,'MarkerSize',7),grid on,
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('phase (deg)'),xlabel('frequency (rad/s)'),
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n The plots show that the inputs provide sufficient '),
fprintf('\n data information content for simultaneous estimates '),
fprintf('\n of the frequency response of the dynamic system. \n\n'),
return
