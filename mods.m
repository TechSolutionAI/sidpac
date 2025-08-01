function y = mods(n,d)
%
%  MODS  Computes the remainder of n/d, where d is an integer.
%
%  Usage: y = mods(n,d);
%
%  Description:
%
%    Computes the remainder of n/d, where d is an integer.
%
%  Input:
%    
%    n = dividend.
%    d = integer divisor.
%
%  Output:
%
%    y = n - fix(n/d)*d.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      02 Mar 1996 - Created and debugged, EAM.
%      24 Jun 2017 - Changed name to mods.m, EAM.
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
if d==0
  y=n;
  return,
end
if n==d
  y = 0;
  return,
end
d=round(d);
y = n - fix(n/d)*d;
return
