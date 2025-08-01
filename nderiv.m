function zsd = nderiv(z,dt,k,n)
%
%  NDERIV  Generalized version of deriv.m, with selectable neighboring points and model order.  
%
%  Usage: zsd = nderiv(z,dt,k,n);
%
%  Description:
%
%    Computes smoothed derivatives of measured time series 
%    by differentiating a local nth order least squares fit 
%    to the set of points consisting of each data point 
%    and its nearest k neighboring points on either side.  
%    Points near the ends of the time series use the nearest
%    2*k+1 data points.  
%
%  Input:
%    
%     z = vector or matrix of measured time series.
%    dt = sampling interval, s.
%     k = number of neighboring points used on each side (optional, default=5). 
%     n = local polynomial order (optional, default=2).
%
%  Output:
%
%   zsd = vector or matrix of smoothed time derivatives.
%

%
%    Calls:
%      reggen.m
%      misvd.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      27 Dec 2001 - Created and debugged, EAM.
%      08 Mar 2016 - Updated capability and notation, EAM.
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
[npts,no]=size(z);
zsd=zeros(npts,no);
%
%  Integer k is the number of neighboring points 
%  on each side that are used for the smoothed
%  derivative calculation.  Larger values of k 
%  correspond to a lower cut-off frequency 
%  for the smoothed derivative.
%  Integer n is the order of the local 
%  least squares model fit to the data. 
%
if nargin < 4
  n=2;
end
if nargin < 3
  k=5;
end
%
%  Need k >= n to get an over-determined system of equations 
%  necessary for smoothing.  
%
if k < n
  error('Input error - not enough neighboring points for selected n')
end
%
%  Use 2*k points at the endpoints, 
%  then differentiate the least-squares 
%  fit to get the derivative.   
%
x=reggen([0:1:2*k]',n,n,1);
xtx=x'*x;
zi=z([1:2*k+1],:);
a=misvd(xtx)*(x'*zi);
%
%  Smoothed initial derivatives are computed
%  from the local identified model. 
%
for j=2:n+1,
  zsd([1:k],:)=zsd([1:k],:) + (j-1)*x([1:k],j-1)*a(j,:)/dt;
end
%
%  Final points.
%
zl=z([npts-2*k:npts],:);
a=misvd(xtx)*(x'*zl);
%
%  Smoothed final derivatives are computed
%  from the local identified model. 
%
for j=2:n+1,
  zsd([npts-k+1:npts],:)=zsd([npts-k+1:npts],:) + (j-1)*x([k+2:2*k+1],j-1)*a(j,:)/dt;
end
%
%  Variable nth order local least squares fit 
%  with variable number of neighboring points k.
%
%  Number of regressors in the local fit equals
%  the fit order plus one for the constant term.
%  Number of points equals k neighbors on both 
%  sides, plus the center point.  
%
%  Assemble the regressor matrix for the local
%  least squares fit.  
%
x=reggen([-k:1:k]',n,n,1);
smat=misvd(x'*x)*x';
%
%  Second row of smat multiplies the z data 
%  to compute the linear parameter estimate, 
%  which equals the derivative at the center point.
%  Divide by dt to account for the use of 
%  integers for time steps in the local 
%  least squares fit calculation.  
%
svec=smat(2,:)/dt;
for n=-k:k,
  j=n+k+1;
  zsd(k+1:npts-k,:)=zsd(k+1:npts-k,:)+svec(j)*z(k+1+n:npts-k+n,:);
end
return
