function f = alias_freqs(fa,dt,n)
%
%  ALIAS_FREQS  Computes frequencies that can be aliased by discrete-time sampling. 
%
%  Usage: f = alias_freqs(fa,dt,n);
%
%  Description:
%
%    Computes n frequencies in the vector output f 
%    that are aliased to the input frequency fa Hz 
%    in the range [0,fn] Hz as a result of discrete-time 
%    sampling every dt s, where fn is the 
%    Nyquist frequency, fn=1/(2*dt).  
%
%  Input:
%
%    fa = alias frequency, 0<= fa < (1/(2*dt) Hz.
%    dt = sampling interval, s.
%     n = number of frequencies in output vector f (optional, default=10).
%
%  Output:
%
%     f = vector of n frequencies that alias to fa, Hz.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      06 Oct 2011 - Created and debugged, EAM.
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

if nargin < 3 || isempty(n)
  n=10;
end
n=round(n);
n=max(1,min(n,1000));
%
%  Round off sampling interval to nearest integer sample rate
%  if dt is less than 1 s.
%
dt=abs(dt);
if dt < 1
  dt=1/round(1/dt);
end
%
%  Sampling frequency fs, and Nyquist frequency fn.
%
fs=1/dt;
fn=fs/2;
%
%  Make sure fa is in the range 0 <= fa < fn.
%
if fa<0 || fa>=fn
  error('Input fa out of range, 0 <= fa < 1/(2*dt)')
end
%
%  Compute the n alias frequencies.
%
f=zeros(n,1);
f(1)=fa + fs - 2*fa;
for j=2:n,
  if mod(j,2)
%
%  Odd j.
%
    f(j) = f(j-1) + fs - 2*fa;
  else
%
%  Even j.
%
    f(j) = f(j-1) + 2*fa;
  end
end
return
