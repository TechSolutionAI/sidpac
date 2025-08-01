function xf = rtfilt(b,a,x,lrsf)
%
%  RTFILT  Real-time discrete filter.
%
%  Usage: xf = rtfilt(b,a,x,lrsf);
%
%  Description:
%
%    Filters input data x using the discrete filter 
%    numerator coefficients b and denominator coefficients a.  
%    Input data x can be a scalar or column vector.  This 
%    routine operates stepwise for real-time applications.  
%    Input lrsf is used to restart the filter.  
%
%  Input:
%    
%       b = discrete filter numerator coefficients.
%       a = discrete filter denominator coefficients.
%       x = current scalar or vector data.
%    lrsf = filter restart flag
%           = 1 to restart the filter.
%           = 0 for normal operation.
%
%  Output:
%
%      xf = filtered scalar or vector data.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      05 Nov 1999 - Created and debugged, EAM.
%      28 Apr 2008 - Modified for arbitrary numerator and denominator orders, EAM.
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
persistent xp xfp
%
%  Filter numerator and denominator orders.
%
nord=length(b)-1;
dord=length(a)-1;
%
%  Number of quantities to be filtered is n.
%
n=length(x);
%
%  Make sure the first element of a is unity.
%
% if a(1)~=1
%   b=b/a(1);
%   a=a/a(1);
% end
if lrsf == 1
%
%  Initialize the past values vectors.
%
  xf=x;
  xp=x*ones(1,nord);
  xfp=x*ones(1,dord);
else
%
%  Implement the digital filter.
%
  xf=(sum((b(ones(n,1),:).*[x,xp])')...
     -sum((a(ones(n,1),[2:dord+1]).*xfp)'))';
%
%  Update past values vectors.
%
  xp=[x,xp(:,[1:nord-1])];
  xfp=[xf,xfp(:,[1:dord-1])];
end
return
