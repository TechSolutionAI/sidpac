function rsq = r2(x,z,p,ladj)
%
%  R2  Computes the coefficient of determination metric.  
%
%  Usage: rsq = r2(x,z,p,ladj);
%
%  Description:
%
%    Computes the coefficient of determination (R2) metric 
%    for fitting the linear regression model y=x*p to measured z.  
%    The output is the R2 statistic for model structure determination.
%    This routine works for real or complex data.  
%
%  Input:
%    
%      x = matrix of column vector regressors.
%      z = measured output vector or matrix.
%      p = vector or matrix of model parameters. 
%   ladj = adjusted R2 flag (optional):
%          = 0 for R2 (default)
%          = 1 for adjusted R2
%
%  Output:
%
%    rsq = coefficient of determination (R2) metric, percent.
%
%        R2 = 100*(1 - sse/sst);
%       sst = z'*z - npts*zbar*zbar;
%       sse = (z-x*p)'*(z-x*p);
%    R2_adj = 100*(1 - ((npts-1)/(npts-np))*(1-R2));
%           = 100*(1 - ((npts-1)/(npts-np))*(sse/sst));
% 

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      16 Aug 2007 - Created and debugged, EAM.
%      07 Jul 2009 - Modified for more than one output, 
%                    added adjusted R2 option, EAM.
%      14 Jan 2013 - Modified to remove small imaginary parts
%                    due to round-off error, EAM.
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
[npts,n]=size(z);
np=size(p,1);
if nargin<4 || isempty(ladj)
  ladj=0;
end
zbar=mean(z);
sst=zeros(n,1);
sse=zeros(n,1);
rsq=zeros(1,n);
y=x*p;
for j=1:n,
%
%  Use real(.) to remove small imaginary parts due to round-off error.  
%
  sst(j)=real(z(:,j)'*z(:,j) - npts*zbar(j)*conj(zbar(j)));  
  sse(j)=real((z(:,j)-y(:,j))'*(z(:,j)-y(:,j)));
  rsq(j)=1-sse(j)/sst(j);
  if ladj==1
    rsq(j)=1-((npts-1)/(npts-np))*(1-rsq(j));
  end
  rsq(j)=100*rsq(j);
end
return
