function p = gauss(x,xbar,var,lwgt)
%
%  GAUSS  Computes values of a Gaussian probability density function.  
%
%  Usage: p = gauss(x,xbar,var,lwgt);
%
%  Description:
%
%    Computes Gaussian probability density function 
%    values p for the row vectors in x. 
%    Inputs xbar and var contain the mean values
%    and variances for the Gaussian distribution 
%    for each column of x, or equivalently
%    for each element of the row vector.   
%    Input var can be the covariance matrix or 
%    a vector of variances, corresponding to a diagonal 
%    covariance matrix.  A single column of values in x 
%    with a scalar xbar and var gives the Gaussian probability 
%    density function for the values of x sampled
%    from a Gaussian distribution with mean xbar 
%    and variance var.  Input lwgt=1 scales the 
%    probability density function maximum value to 1,
%    so that the outputs p are weights that can 
%    be used for surface blending.  Output p is a vector 
%    with length size(x,1).    
%
%  Input:
%
%       x = matrix of random variable row vectors.
%    xbar = vector of mean values.
%     var = vector of variances, or the covariance matrix.
%    lwgt = weighting function flag:
%           = 0 for Gaussian probability density function (default)
%           = 1 for Gaussian weighting function
%
%  Output:
%
%       p = Gaussian weighting function values.  
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      02 May 2008 - Created and debugged, EAM.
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
%
%  Input dimension checks.
%
xbar=cvec(xbar)';
if length(xbar)~=n 
  error('Input dimension mismatch in gauss.m')
end
if (~isvector(var) && size(var,1)~=size(var,2)) 
  error('Variance dimension mismatch in gauss.m')
end
%
%  Gaussian probability density function default.
%
if nargin < 4 || isempty(lwgt)
  lwgt=0;
end
%
%  Use the first variance for all random variables
%  if less than n variances are input.  
%
if (isvector(var) && length(var)~=n)
  var=var(1)*ones(n,1); 
end
%
%  Diagonal covariance matrix.
%
if isvector(var)
  var=diag(var);
end
%
%  Compute the Gaussian probability density or weighting function.
%
z=x-ones(npts,1)*xbar;
if lwgt==1
  k=1;
else
  k=1/sqrt(((2*pi)^n)*det(var));
end
ivar=inv(var);
p=zeros(npts,1);
for i=1:npts,
  p(i)=k*exp(-0.5*(z(i,:)*ivar*z(i,:)'));
end
return
