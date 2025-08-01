function [u,t,pf,ud] = mkmsin(amp,f,ph,pwr,dt,T)
%
%  MKMSIN  Creates multiple component sinusoidal inputs using sine functions.  
%
%  Usage: [u,t,pf,ud] = mkmsin(amp,f,ph,pwr,dt,T);
%
%  Description:
%
%    Assembles a multicomponent sinusoid using 
%    sine functions with frequencies f and 
%    phase shifts ph, as follows:
%
%      u = amp*sum(sqrt(pwr(k))*sin(2*pi*f(k)*t + ph(k)))
%
%    where t = [0:dt:T]'.  This routine can be 
%    used to assemble multisine inputs.  
%    For multiple inputs, the data in f, 
%    ph, and pwr should be arranged by column, 
%    so the jth column of u is based
%    on the jth column of the input quantities.  
%    The jth element of input vector amp is the 
%    amplitude of the jth column of u.  
%    Output ud is the analytic time derivative of u.
%
%  Input:
%
%     amp = amplitude(s).
%       f = frequencies for each sine component, Hz.  
%      ph = phase angles for each sine component, rad.
%     pwr = power spectrum for each input (sum(pwr)=1).
%      dt = sampling interval, s.
%       T = time length, s.
%
%  Output:
%
%       u = composite multiple sine signal.
%       t = time vector, s.
%      pf = relative peak factor.
%      ud = analytic time derivative of u.
%

%
%    Calls:
%      peakfactor.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      16 Jan 2008 - Created and debugged, EAM.
%      13 May 2009 - Added ud output, EAM.
%      08 Aug 2016 - Updated comments, EAM.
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
t=[0:dt:T]';
npts=length(t);
[nf,m]=size(f);
w=2*pi*f;
u=zeros(npts,m);
ud=zeros(npts,m);
if length(amp)~=m
  amp=amp(1)*ones(m,1);
end
%
%  Compute the composite multisine signal.  
%
for j=1:m,
  for k=1:nf,
    u(:,j) = u(:,j) + sqrt(pwr(k,j))*sin(w(k,j)*t + ph(k,j));
    ud(:,j) = ud(:,j) + w(k,j)*sqrt(pwr(k,j))*cos(w(k,j)*t + ph(k,j));
  end
  u(:,j)=amp(j)*u(:,j);
  ud(:,j)=amp(j)*ud(:,j);
end
%
%  Compute the peak factor.
%
pf=peakfactor(u);
return
