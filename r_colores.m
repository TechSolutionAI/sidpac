function [crb,crbo,y,p,sv] = r_colores(x,z,svlim,crb0)
%
%  R_COLORES  Parameter covariance for colored residuals from linear regression.
%
%  Usage: [crb,crbo,y,p,sv] = r_colores(x,z,svlim,crb0);
%
%  Description:
%
%    Computes the Cramer-Rao bounds for least squares regression
%    parameter estimation in the time domain, both conventionally 
%    and accounting for the actual frequency content of the residuals.  
%    The regression model is y=x*p.  The routine also computes
%    the least squares estimate of parameter vector p, 
%    where y=x*p and y matches the measured quantity z 
%    in a least squares sense.  The singular values of the information
%    matrix, which indicate the conditioning of the least squares
%    solution, are placed in output vector sv.  Inputs specifying the 
%    minimum singular value ratio svlim and prior estimated parameter 
%    covariance matrix crb0 are optional. 
%
%  Input:
%
%      x = matrix of column regressors.
%      z = measured output vector.
%  svlim = minimum singular value ratio for matrix inversion (optional).
%   crb0 = prior parameter covariance matrix (optional).
%
%  Output:
%
%    crb = corrected Cramer-Rao bounds accounting for colored residuals.
%   crbo = conventional Cramer-Rao bounds.
%      y = model output vector.
%      p = vector of parameter estimates.
%     sv = vector of singular values of the information matrix.
%

%
%    Calls:
%      misvd.m
%      xcorrs.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      11 Mar 1998 - Created and debugged, EAM.
%      12 Apr 2001 - Made svlim input optional, EAM.
%      15 Jun 2002 - Replaced loops with matrix multiply, EAM.
%      09 Aug 2006 - Replaced xcorr.m with xcorrs.m, EAM.
%      22 May 2013 - Added prior information option, EAM.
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
if nargin<3 || isempty(svlim)
  svlim=eps*npts;
end
if svlim <=0
  svlim=eps*npts;
end
xtx=x'*x;
%xtxi=inv(xtx);
[xtxi,sv]=misvd(xtx,svlim);
p=xtxi*x'*z;
y=x*p;
v=z-y;
s2=(v'*v)/(npts-np);
crbo=s2*xtxi;
Mo=xtx/s2;
sen=x;
%
%  Compute a biased estimate of the residual autocorrelation, 
%  because the unbiased calculation has undesirable end effects
%  in the autocorrelation estimate.  
%
rvv=xcorrs(v,'biased');
nmid=npts;
rvvmat=zeros(npts,npts);
for k=1:npts,
  rvvmat(k,:)=rvv(nmid-k+1:nmid-k+npts)';
end
%
%  Corrected Cramer-Rao bound calculation outer loop.
%
%crbsum=zeros(np,np);
%for i=1:npts,
%
%  Inner loop sum.
%
%  Use the fact that rvv(i-j)=rvv(j-i), then add one because 
%  the initial rvv vector index is one, not zero.
%
%  indx=nmid-i+1;
%  sumat=rvv([indx:indx+npts-1])'*sen;
%  crbsum=crbsum + sen(i,:)'*sumat;
%end
crb=xtxi'*sen'*rvvmat*sen*xtxi;
%
%  Modifications for prior information.
%
%  Only implement the modifications for 
%  prior information if crb0 is provided as input.  
%
if nargin==4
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
%  that resulted in crb0.  
%
    M0=misvd(crb0);
  else
    M0=zeros(np,np);
    fprintf('\nMisspecified crb0 was ignored\n\n')
  end
%
%  The information matrix associated with the 
%  corrected crb matrix is the inverse of the crb matrix.  
%
  M=misvd(crb);
%
%  Corrected Cramer-Rao bound matrix 
%  including prior information.
%
  crb=misvd(M + M0);
%
%  Conventional Cramer-Rao bound matrix
%  including prior information.
%
  crbo=misvd(Mo + M0);
end
return
