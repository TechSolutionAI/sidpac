function [u,t] = mksqw(amp,tpulse,npulse,tdelay,dt,T)
%
%  MKSQW  Creates multi-step square wave inputs.  
%
%  Usage: [u,t] = mksqw(amp,tpulse,npulse,tdelay,dt,T);
%
%  Description:
%
%    Creates an alternating square wave vector of length
%    T, with single pulse time tpulse, pulse amplitudes amp, and 
%    individual integer pulse widths given by the elements of npulse.  
%
%  Input:
%
%       amp = amplitudes for each pulse.
%    tpulse = time for a single pulse, s.
%    npulse = vector of integer pulse widths, e.g., npulse = [3 2 1 1].  
%    tdelay = time delay before the square wave starts, s.
%        dt = sampling interval, s.
%         T = time length, s.
%
%  Output:
%
%         u = alternating square wave vector.  
%         t = time vector.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History: 
%      01 May 1997 - Created and debugged, EAM.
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
u=zeros(npts,1);
%
%  Make sure npulse input is in the correct form.
%
indx=find(npulse~=0);
npulse=abs(npulse(indx));
npulse=round(npulse);
np=length(npulse);
%
%  Set pulse amplitudes.
%
if length(amp)~=np
  amp=amp(1)*ones(1,np);
end
%
%  Compute delay offset.
%
n0=round(tdelay/dt) + 1;
%
%  Variable s carries the sign.
%
s=1;
%
%  Generate the square wave. 
%
for j=1:np,
  n1=n0 + round(npulse(j)*tpulse/dt);
  u(n0+1:n1)=s*amp(j)*ones(n1-n0,1);
  n0=n1;
  s=-s;
end
%
%  Correct the length if sum(npulse)*tpulse > T.
%
u=u(1:npts);
return
