function pf = peakfactor(u)
%
%  PEAKFACTOR  Computes the relative peak factor of a time series.  
%
%  Usage: pf = peakfactor(u);
%
%  Description:
%
%    Computes the relative peak factor for the input vector 
%    or matrix of column vectors u.  Relative peak factor is 
%    defined by:
%
%      pf = (max(u)-min(u))./(2*sqrt(2)*rms(u))
%
%    Relative peak factor for a single sinusoid equals 1.
%
%  Input:
%    
%     u = vector or matrix of column vector time histories.
%
%  Output:
%
%     pf = relative peak factor.
%

%
%    Calls:
%      rms.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      18 Mar 2003 - Created and debugged, EAM.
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
pf=(max(u)-min(u))./(2*sqrt(2)*rms(u));
return
