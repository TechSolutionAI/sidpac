function [y,p,crb,s2,xm,sv] = lesq(x,z,svlim,p0,crb0)
%
%  LESQ  Least squares linear regression.  
%
%  Usage: [y,p,crb,s2,xm,sv] = lesq(x,z,svlim,p0,crb0);
%
%  Description:
%
%    Computes the least squares estimate of the real parameter 
%    vector p, where y=x*p and y matches the measured 
%    quantity z in a least squares sense.  The model output y, 
%    the estimated parameter covariance matrix crb, and 
%    the model fit error variance s2, are estimated based on the 
%    parameter estimate p.  Inputs specifying the minimum  
%    singular value ratio svlim, prior estimated parameter vector p0, 
%    and prior estimated parameter covariance matrix crb0 
%    are optional.  This routine works for real or complex data.  
%
%  Input:
%
%      x = matrix of column regressors.
%      z = measured output vector.
%  svlim = minimum singular value ratio for matrix inversion (optional).
%     p0 = prior parameter vector (optional).
%   crb0 = prior parameter covariance matrix (optional).
%
%  Output:
%
%      y = model output vector.
%      p = vector of parameter estimates.
%    crb = estimated parameter covariance matrix.
%     s2 = model fit error variance estimate.
%     xm = matrix of column vector model terms.  
%     sv = vector of singular values of the information matrix.
%

%
%    Calls:
%      misvd.m
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     07 Jun 1997 - Created and debugged, EAM.
%     23 Sep 2000 - Added prior information options, EAM.
%     24 Feb 2001 - Corrected comments, EAM.
%     30 Sep 2001 - Removed unnecessary s20 input, EAM.
%     20 Sep 2004 - Updated comments, added xm output, EAM.
%     23 Feb 2018 - Modified to handle empty p0 or crb0, EAM.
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

%
%  Initialization.
%
[npts,np]=size(x);
xm=x;
if nargin < 3 || isempty(svlim)
  svlim=eps*npts;
end
if svlim <= 0
  svlim=eps*npts;
end
%
%  Standard least squares parameter estimation
%  using input data only.  
%
xtx=real(x'*x);
%xtxi=inv(xtx);
[xtxi,sv]=misvd(xtx,svlim,0);
%p=xtx\real(x'*z);
p=xtxi*real(x'*z);
y=x*p;
%
%  Real s2 used to remove round-off error.
%
s2=real((z-y)'*(z-y))/(npts-np);
crb=s2*xtxi;
%
%  Modifications for prior information.
%
%  Only implement the modifications for 
%  prior information if both p0 
%  and crb0 are provided as inputs.  
%
if nargin==5 && ~isempty(p0) && ~isempty(crb0)
%
%  Check crb0 dimensions.
%
  [m,n]=size(crb0);
  if m~=np || n~=np
    error('Input matrix crb0 has wrong dimensions')
  end
%
%  Check for non-singular crb0.
%
  if (1/cond(crb0))>0
%
%  The value of misvd(crb0) is xtx0/s20, or M0, which 
%  is the prior information matrix required 
%  in subsequent expressions.  It is therefore not 
%  necessary to explicitly specify s20, the fit error 
%  variance for the prior parameter estimation
%  that resulted in p0 and crb0.  
%
    M0=misvd(crb0,svlim,0);
  else
    M0=zeros(np,np);
  end
  p0=cvec(p0);
%
%  Combined information matrix.  Using summed values 
%  scaled by the model error variance estimate is 
%  equivalent to weighted least squares regression 
%  using a concatenated set of equations.  
%
  xtxi=misvd(xtx/s2 + M0,svlim,0);
%
%  For the prior information, x'*z = (x'*x)*p.
%
%  Note that the variance weighting is 
%  included in the expression below.  
%
  p=xtxi*(real(x'*z)/s2 + M0*p0);
  y=x*p;
%
%  Cramer-Rao bound matrix for the weighted  
%  least squares formulation that includes 
%  the prior information.  
%
  crb=xtxi;
%
%  Computing a single model error variance for 
%  the weighted least squares problem does not 
%  make sense, because the model error variances
%  are different for the two parts of the 
%  weighted least squares problem.  Output s2
%  is for the x and z data only, ignoring all 
%  prior information. 
%
end
return
