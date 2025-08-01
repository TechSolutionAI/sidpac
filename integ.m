function val = integ(x,dt,val0,ltype)
%
%  INTEG  Finds the time integral of a time series.  
%
%  Usage: val = integ(x,dt,val0,ltype);
%
%  Description:
%
%    Implements time integration of a time series.
%
%  Input:
%    
%      x = matrix of column vector time series.
%     dt = sampling interval, s.
%   val0 = initial condition row vector (optional, default=0).
%  ltype = integration method:
%          0 = trapezoidal method (default)
%          1 = Simpson's rule
%
%  Output:
%
%    val = time integral of column vector time series.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      25 Feb 2002 - Created and debugged, EAM.
%      29 Oct 2008 - Added Simpson's rule, 
%                    updated notation and comments, EAM.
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
[npts,n]=size(x);
val=zeros(npts,n);
if nargin < 4
  ltype=0;
else
  if ltype~=0 && ltype~=1
    error('Illegal integration type')
  end
end
if nargin < 3
  val0=zeros(1,n);
end
val0=cvec(val0)';
val(1,:)=val0;
if ltype==1
%
%  Trapezoidal rule for the first point.
%
  val(2,:)=val(1,:) + dt*(x(1,:)+x(2,:))/2;
%
%  Simpson's rule for the other points.  
%
  for i=3:npts,
    val(i,:)=val(i-2,:) + dt*(x(i-2,:)+4*x(i-1,:)+x(i,:))/3;
  end
else
%
%  Trapezoidal rule.
%
  for i=2:npts,
    val(i,:)=val(i-1,:) + dt*(x(i-1,:)+x(i,:))/2;
  end
end
return
