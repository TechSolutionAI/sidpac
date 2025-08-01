function Y = ftskew(p,U,w,x0,c)
%
%  FTSKEW  Frequency-domain time skew model.  
%
%  Usage: Y = ftskew(p,U,w,x0,c);
%
%  Description:
%
%    Frequency-domain model for time skew estimation.
%
%  Input:
%
%    p = parameter vector.
%    U = regressor vectors in the frequency domain.
%    w = frequency vector, rad/s.
%   x0 = initial state vector.
%    c = vector of constants.
%
%  Output:
%
%    Y = model output vector in the frequency domain.
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      04 Dec 2015 - Created and debugged, EAM.
%      28 Aug 2018 - Modified for multiple time skews, EAM.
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
jw=sqrt(-1)*cvec(w);
%
%  Estimate alpha time skew in the frequency domain. 
%
Y=U.*exp(-jw*cvec(p)');
return
