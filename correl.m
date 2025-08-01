function corr = correl(cvar)
%
%  CORREL  Computes the estimated parameter correlation matrix.  
%
%  Usage: corr = correl(cvar);
%
%  Description:
%
%    Computes correlation matrix from the covariance matrix cvar.
%
%  Input:
%    
%    cvar = covariance matrix.
%
%  Output:
%
%    corr = correlation matrix.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      27 Mar 1995 - Created and debugged, EAM.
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
[n,m]=size(cvar);
corr=zeros(n,n);
for i=1:n,
  for j=1:n,
    corr(i,j)=cvar(i,j)/(sqrt(cvar(i,i))*sqrt(cvar(j,j)));
  end
end
return
