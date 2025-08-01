function [vdp,vif,reg,xn,xno,sv,tv] = regmclin(x,lcm)
%
%  REGMCLIN  Computes regressor multiple collinearity diagnostics.  
%
%  Usage: [vdp,vif,reg,xn,xno,sv,tv] = regmclin(x,lcm);
%
%  Description:
%
%    Computes normalized regressor correlation matrix 
%    from the input regressor matrix x, computes multicollinearity
%    diagnostics and reports high multiple regressor
%    collinearities.  This routine works for real or complex data.  
%
%  Input:
%    
%        x = matrix of column regressors.
%      lcm = flag to select the computation method (optional) 
%            for the variance decomposition proportions:
%            = 0 for singular value decomposition (default)
%            = 1 for Gram-Schmidt orthogonalization
%
%  Output:
%
%      vdp = variance decomposition proportions.
%      vif = variance inflation factors.
%      reg = matrix of indices for the correlated regressors (in each row).  
%       xn = matrix of normalized centered column regressors.
%      xno = matrix of orthonormal centered column regressors.
%       sv = diagonal matrix of singular values.
%       tv = matrix of influence vectors.
%

%
%    Calls:
%      corx.m
%      gsorth.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      15 Feb 2012 - Created and debugged, EAM.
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
if nargin<2 || isempty(lcm) || lcm~=1
  lcm=0;
end
%
%  Normalize and center the regressors.
%
[corlm,sx,xn]=corx(x,1);
if n <= 1
  reg=1;
  return
end
%
%  Compute variance decomposition proportions.
%
if lcm==0
%
%  Using singular value decomposition.  
%
  [xno,sv,tv]=svd(xn,0);
else
%
%  Using Gram-Schmidt orthogonalization.  
%
  [xo,a]=gsorth(xn);
  tv=a;
  sv=sqrt(diag(xo'*xo));
  xno=xo*(diag(ones(n,1)./sv));
  sv=diag(sv);
end
phi=zeros(n,n);
for j=1:n,
  phi(:,j)=(tv(:,j).*tv(:,j))/(sv(j,j)*sv(j,j));
end
%
vdp=zeros(n,n);
for j=1:n,
  for k=1:n,
    vdp(k,j)=phi(k,j)/sum(phi(k,:));
  end
end
%
%  Compute variance inflation factors using ordinary least squares. 
%
vif=zeros(n,1);
reg=[];
for j=1:n,
  p=xno(:,[1:n]~=j)\xn(:,j);
  r2m=r2(xno(:,[1:n]~=j),xn(:,j),p);
  vif(j)=1/(1-(r2m/100));
  if vif(j)>10
    if isempty(reg)
      reg=j;
    else
      reg=[reg;j];
    end
  end
end
return
