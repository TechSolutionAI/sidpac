function xavg = mavg(x,n)
%
%  MAVG  Computes the moving average of a time series.
%
%  Usage: xavg = mavg(x,n);
%
%  Description:
%
%    Computes the moving average of a time series x using 
%    the last n values in x.  Output xavg is the new moving average.  
%
%  Input:
%    
%       x = vector time series.
%       n = number of terms used in the moving average.  
%
%  Output:
%
%    xavg = moving average of the last n values of x.  
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      16 Nov 2010 - Created and debugged, EAM.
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
x=cvec(x);
if n > length(x)
  xavg=mean(x);
else
  xavg=mean(x(end-n+1:end));
end
return

