function [y,x] = dtfsim(b,a,u,x0)
%
%  DTFSIM  Computes response for discrete-time transfer function models.  
%
%  Usage: [y,x] = dtfsim(b,a,u,x0);
%
%  Description:
%
%    Propagates the discrete equation:
%
%    a(1)*y(i) = b(1)*u(i) + b(2)*u(i-1) + ... + b(m+1)*u(i-m)
%                - a(2)*y(i-1) - a(3)*y(i-2) - ... - a(n+1)*y(i-n)
%
%    where m=length(b) and n=length(a).
%
%  Input:
%    
%      b = discrete filter numerator coefficients.
%      a = discrete filter denominator coefficients.
%      u = input vector or matrix.
%     x0 = state vector initial condition (optional, default = 0).
%
%  Output:
%
%      y = discrete output vector.
%      x = discrete state vector.
%
%

%
%    Calls:
%      cvec.m
%      rtfilt.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Jan 2010 - Created and debugged, EAM.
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
[npts,nc]=size(u);
b=cvec(b)';
a=cvec(a)';
a=a/a(1);
b=b/a(1);
if nargin < 4 || isempty(x0)
  x0=zeros(nc,1);
end
x0=cvec(x0);
x=zeros(npts,nc);
%
%  Initialize the filter.
%
x0=rtfilt(b,a,x0,1);
%
%  Compute the output from the filter
%  for each column of u.
%
for i=1:npts,
  x(i,:)=rtfilt(b,a,u(i,:)',0)';
end
y=x;
return
