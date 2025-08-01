%
%  MSSWP_DEMO  Demonstrates orthogonal optimized multi-sine input design.
%
%  Usage: msswp_demo;
%
%  Description:
%
%    Demonstrates orthogonal optimized multi-sine 
%    input design for multiple inputs, and uses
%    frequency-domain analysis to examine the results.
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
%      mkmsin.m
%      tfsim.m
%      cmpbode.m
%      buzz.m
%      fint.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      25 Sep 2014 - Created and debugged, EAM.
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
fprintf('\n\n Orthogonal Optimized Multi-Sine Input Design Demonstration ')
%
%  Design the orthogonal optimized multi-sine inputs,
%  if that has not been done already.  
%
fprintf('\n\n Design orthogonal optimized multi-sine inputs for three inputs. ')
fprintf('\n\n Press any key to continue ... '),pause,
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
%  Design the orthogonal optimized multi-sine inputs.
%
  [u,t,pf,f,M,ph] = mkmsswp(amp,fmin,fmax,dt,T,ni,fu,pwr);
  to=t;
  uo=u;
end
fprintf('\n\n\n The plots show the %i designed inputs. ',ni),
figure(1),
set(gcf,'Units','Normalized'),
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
%  Frequency domain.
%
fprintf('\n\n\n Now transform to the frequency domain using frequencies that are multiples of 1/T.'),
f=[1/T:1/T:max(max(fui))/T]';
w=2*pi*f;
U=fint(u,t,w);
figure(2),
set(gcf,'Units','Normalized'),
set(gcf,'Position',[0.4917 0.3600 0.5042 0.5567]),
for j=1:ni,
  subplot(ni,1,j),plot(f,abs(U(:,j)),'ro','LineWidth',1.5,'MarkerSize',5),
  grid on,ylabel(['U( : ,',num2str(j),' )']),
end
xlabel('frequency (Hz)'),
fprintf('\n\n The plots show frequency domain data for the %i designed inputs. ',ni),
fprintf('\n\n There is no leakage, and the inputs are orthogonal in the frequency domain as well.'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Finer frequency resolution.
%
fprintf('\n\n\n Now use finer resolution for the analysis frequencies, to see the scalloping.'),
ff=[1/T:1/(20*T):max(max(fui))/T]';
wf=2*pi*ff;
Uf=fint(u,t,wf);
figure(3),
set(gcf,'Units','Normalized'),
set(gcf,'Position',[0.4917 0.3600 0.5042 0.5567]),
for j=1:ni,
  subplot(ni,1,j),plot(f,abs(U(:,j)),'bx',ff,abs(Uf(:,j)),'r:','MarkerSize',5,'LineWidth',1.5),
  grid on,ylabel(['U( : ,',num2str(j),' )']),
  if j==1,
    legend('1/T spacing','finer spacing'),
  end
end
xlabel('frequency (Hz)'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Demonstrate leakage from time length change.  
%
fprintf('\n\n\n Now change the time length to 19 s, '),
fprintf('\n but keep the analysis frequencies at multiples of 1/20 Hz.'),
tindx=find(t<=19);
Ut=fint(u(tindx,:),t(tindx),w);
figure(4),
set(gcf,'Units','Normalized'),
set(gcf,'Position',[0.4917 0.3600 0.5042 0.5567]),
for j=1:ni,
  subplot(ni,1,j),plot(f,abs(U(:,j)),'ro',f,abs(Ut(:,j)),'bx','MarkerSize',5,'LineWidth',1.5),
  grid on,ylabel(['U( : ,',num2str(j),' )']),
  if j==1,
    legend('20 s data length','19 s data length'),
  end
end
xlabel('frequency (Hz)'),
fprintf('\n\n This shows obvious leakage.'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Demonstrate leakage from analysis frequency change.  
%
fprintf('\n\n\n Now change analysis frequencies away from multiples of 1/20 Hz,'),
fprintf('\n but keep the time length at 20 s.'),
fm=[1/T:1.32/T:max(max(fui))/T]';
wm=2*pi*fm;
Um=fint(u,t,wm);
figure(5),
set(gcf,'Units','Normalized'),
set(gcf,'Position',[0.4917 0.3600 0.5042 0.5567]),
for j=1:ni,
  subplot(ni,1,j),plot(ff,abs(Uf(:,j)),'r:',fm,abs(Um(:,j)),'bx','MarkerSize',5,'LineWidth',1.5),
  grid on,ylabel(['U( : ,',num2str(j),' )']),
end
xlabel('frequency (Hz)'),
fprintf('\n\n This gives an accurate result, accounting for the leakage.'),
fprintf('\n\n End of Demonstration \n\n')
return
