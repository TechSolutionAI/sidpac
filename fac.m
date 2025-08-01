function y = fac(n)
%
%  FAC  Computes n factorial.
%
%  Usage: y = fac(n);
%
%  Description:
%
%    Computes n factorial.
%
%  Input:
%    
%    n = positive integer.
%
%  Output:
%
%    y = n factorial.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      07 Feb 1992 - Created and debugged, EAM.
%      14 Jan 2010 - Updated to use MATLAB round.m and prod.m routines, EAM.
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
n=round(n);
if n < 0
  y = 0;
else
  if n == 0
     y = 1;
  else
    y = prod([1:n]);
  end
end
return
