function x = dimx(xn,xmin,xmax)
%
%  DIMX  Dimensionalizes normalized variables.  
%
%  Usage: x = dimx(xn,xmin,xmax);
%
%  Description:
%
%    Dimensionalizes normalized data in the columns 
%    of xn, which have values in the interval [-1,1], 
%    to engineering units, using xmin and xmax.
%    Output x is the dimensionalized xn matrix 
%    in engineering units.  
%
%  Input:
%
%     xn = matrix of normalized variable data vectors.
%   xmin = vector of variable minimum values.
%   xmax = vector of variable maximum values.
%
%  Output:
%
%      x = matrix of variable data vectors.
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      17 Jun 2002 - Created and debugged, EAM.
%      23 Apr 2017 - Updated comments, EAM.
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
[npts,n]=size(xn);
%
%  Check the input dimensions.
%
xmin=cvec(xmin);
m=length(xmin);
xmax=cvec(xmax);
k=length(xmax);
if n~=m || n~=k
  error('Input dimension mismatch')
end
%
%  Find the scaling values.
%
xscl=(xmax-xmin)/2;
%
%  Find the center values.
%
xctr=(xmax+xmin)/2;
%
%  Compute the x array in engineering units.
%
x=xn.*(ones(npts,1)*xscl') + ones(npts,1)*xctr';
return
