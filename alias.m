function fa = alias(f,dt)
%
%  ALIAS  Computes frequency aliasing resulting from discrete-time sampling. 
%
%  Usage: fa = alias(f,dt);
%
%  Description:
%
%    Computes alias frequency fa in the range [0,fn] Hz
%    corresponding to the input frequency f Hz 
%    as a result of discrete-time sampling every dt s,
%    where fn is the Nyquist frequency, fn=1/(2*dt).  
%
%  Input:
%
%    f = frequency, Hz.
%   dt = sampling interval, s.
%
%  Output:
%
%   fa = alias frequency, Hz.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      23 Nov 2010 - Created and debugged, EAM.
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
%  Compute the location of f in the aliasing accordion.
%
n=fix(f/fn);
if mod(n,2)
%
%  Odd n.
%
  fa=fn-(f-n*fn);
else
%
%  Even n.
%
  fa=f-n*fn;
end
return


