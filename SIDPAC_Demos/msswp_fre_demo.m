%
%  MSSWP_FRE_DEMO  Demonstrates orthogonal optimized multisine inputs for frequency response estimation.
%
%  Usage: msswp_fre_demo;
%
%  Description:
%
%    Demonstrates orthogonal optimized multisine 
%    input design for multiple inputs, then 
%    demonstrates frequency response estimation.  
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
%      mkmsswp.m
%      sid_plot_setup.m
%      tfsim.m
%      cmpbode.m
%      buzz.m
%      fint.m
%      mkfswp.m
%      frespc.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      17 Jan 2012 - Created and debugged, EAM.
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
%  Design the orthogonal optimized multisine inputs,
%  if that has not been done already.  
%
if ~exist('u','var')
%
%  Number of inputs.
%
  ni=3;
%
%  Excitation time and sampling rate.  
%
  T=20;
  dt=1/50;
%
%  Frequency limits and spacing in Hz.
%
  fmin=0.1;
  fmax=1.6;
  df=1/T;
  dfstp=1;
%
%  Amplitudes all equal to 1.
%
  amp=ones(ni,1);
%
%  Define frequencies for each input
%  by specifying harmonic indices for 
%  each column of fu, which corresponds
%  to the frequencies contained in each
%  of the ni inputs.  
%
%  Use the maximum number of available frequencies
%  separated by dfstp*df.
%
  fui=[1:dfstp:round((fmax-fmin)/df)]';
%
%  Re-arrange to distribute the 
%  frequencies over ni inputs, 
%  corresponding to the columns of fui.
%
  nf=round(length(fui)/ni);
  fui=reshape(fui(1:nf*ni),ni,nf)';
  fu=fui/T;
%
%  Use uniform power spectrum.
%
  pwr=(1/nf)*ones(nf,ni);
%
%  Design the orthogonal optimized multisine inputs.
%
  [u,t,pf,f,M,ph] = mkmsswp(amp,fmin,fmax,dt,T,ni,fu,pwr);
  to=t;
  uo=u;
end
fprintf('\n\n The plots show the %i designed inputs. ',ni),
figure(1),sid_plot_setup,
set(gcf,'Position',[0.4917 0.3600 0.5042 0.5567]),
for j=1:ni,
  subplot(ni,1,j),plot(t,u(:,j),'LineWidth',1.5),grid on,ylabel(['u( : ,',num2str(j),' )']),
end
xlabel('time (s)'),
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n Inner product u''*u =  \n'),
u'*u, 
fprintf('\n which demonstrates orthogonality in the time domain.'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Now apply one input to the dynamic system.
%
fprintf('\n\n\n Now apply one of the inputs to a known dynamic system, '),
fprintf('\n then estimate the frequency response from the data.'),
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n Working ...'),
num=[1,1];
wn1=2*pi*0.5;
zeta1=0.3;
wn2=2*pi*1;
zeta2=0.2;
den=[1/wn1^2,2*zeta1/wn1,1];
%
%  Input number is m.
%
m=2;
% t=[0:dt:2*T]';
% u=[uo;uo([2:size(uo,1)],:)];
y=tfsim(num,den,0,u(:,m),t);
%
%  Add 5 percent white Gaussian noise to the output.
%
nselev=0.05;
z=buzz(y,nselev);
fprintf('\n\n\n The plots show the input and output data. '),
subplot(2,1,1),plot(t,u(:,m),'LineWidth',1.5),grid on,ylabel(['u( : ,',num2str(m),' )']),
subplot(2,1,2),plot(t,z,'LineWidth',1.5),grid on,ylabel('z'),
xlabel('time (s)'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  True system dynamics.
%
fprintf('\n\n\n The plot shows the true frequency response of the dynamic system.'),
wt=[0.1:0.05:10.5]';
[magdbt,pht,wt,magt]=cmpbode(num,den,0,1,wt);
v=axis;axis([.1 100 v(3) v(4)]);
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Frequency responses estimated from the data.
%
fprintf('\n\n\n Compute frequency responses from the data. '),
fprintf('\n\n Press any key to continue ... '),pause,
w=2*pi*f;
Z=fint(z,t,w(:,m));
U=fint(u(:,m),t,w(:,m));
G=Z./U;
%
magdbm=20*log10(abs(G));
phm=unwrap(angle(G))*180/pi;
%
%  Plot the frequency responses.
%
subplot(2,1,1),semilogx(wt,magdbt,w(:,m),20*log10(abs(G)),'x','LineWidth',1.5,'MarkerSize',7),grid on,
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('magnitude (dB)')
legend('true','opt multisine est'),
subplot(2,1,2),semilogx(wt,pht,w(:,m),unwrap(angle(G))*180/pi,'x','LineWidth',1.5,'MarkerSize',7),grid on,
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('phase (deg)'),xlabel('frequency (rad/s)'),
fprintf('\n\n\n The plots show that this input provides sufficient '),
fprintf('\n data information content for an excellent estimate '),
fprintf('\n of the frequency response of the dynamic system. '),
fprintf('\n Similar results can be obtained using any of the %i inputs.',ni),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Frequency sweep and spectral estimation.
%
fprintf('\n\n\n Now use a frequency sweep input and spectral estimation.'),
us = mkfswp(amp(1),0,2*pi*fmin,2*pi*fmax,dt,T,1);
ys=tfsim(num,den,0,us,t);
zs=buzz(ys,nselev);
%
fprintf('\n\n The plots show the input and output data. '),
subplot(2,1,1),plot(t,us,'LineWidth',1.5),grid on,ylabel(['u( : ,',num2str(m),' )']),
subplot(2,1,2),plot(t,zs,'LineWidth',1.5),grid on,ylabel('z'),
xlabel('time (s)'),
fprintf('\n\n Press any key to continue ... '),pause,
%
Tw=T/2;
frf=2;
[mags,phs,fs,cohs,Gzu,Szu,Szz,Suu,Zs,Us] = frespc(zs,us,t,fmin,fmax,Tw,frf,1,0);
ws=2*pi*fs;
%
subplot(2,1,1),semilogx(wt,magdbt,w(:,m),20*log10(abs(G)),'x',...
                        ws,mags,'o','LineWidth',1.5,'MarkerSize',6),grid on,
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('magnitude (dB)')
legend('true','opt multisine est','freq sweep est'),
subplot(2,1,2),semilogx(wt,pht,w(:,m),unwrap(angle(G))*180/pi,'x',...
                        ws,unwrap(phs*pi/180)*180/pi,'o','LineWidth',1.5,'MarkerSize',6),grid on,
v=axis;axis([.1 100 v(3) v(4)]);
ylabel('phase (deg)'),xlabel('frequency (rad/s)'),
fprintf('\n\n\n The plots show that using frequency sweeps and ')
fprintf('\n spectral estimation techniques gives poor results ')
fprintf('\n in the mid to low frequency regions.  This behavior ')
fprintf('\n can be corrected with more data and averaging. ')
fprintf('\n The mid to low frequency results from spectral ')
fprintf('\n estimation look like they could be correct, ')
fprintf('\n but they are not.  Orthogonal optimized ')
fprintf('\n multisines do not have this problem, because ')
fprintf('\n all discrete frequency components act continuously ')
fprintf('\n throughout the maneuver.  Note also that orthogonal ')
fprintf('\n optimized multisine inputs can be applied to mulitple ')
fprintf('\n inputs simultaneously, whereas frequency sweeps ')
fprintf('\n must be applied to one input at a time. ')
fprintf('\n\n End of Demonstration \n\n')
return
