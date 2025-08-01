function [xr,xc] = regsel(x,nreg)
%
%  REGSEL  Removes a selected regressor from a regressor matrix.  
%
%  Usage: [xr,xc] = regsel(x,nreg);
%
%  Description:
%
%    Selects regressor number nreg from the regressor matrix x
%    and puts this regressor in vector xc.  The matrix xr is comprised
%    of the remaining regressors from the original regressor matrix x.
%
%  Input:
%    
%       x = matrix of regressor column vectors.
%    nreg = number of the selected regressor column vector, 
%           counting from left to right.
%
%  Output:
%
%      xr = matrix of regressor column vectors 
%           with regressor number nreg removed.
%      xc = vector regressor number nreg. 
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      21 Jul 1996 - Created and debugged, EAM.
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
[npts,nr]=size(x);
nreg=max(1,min(nr,nreg));
xc=x(:,nreg);
if nr > 1
  xr=zeros(npts,nr-1);
  for i=1:nr
    if i < nreg
      xr(:,i)=x(:,i);
    else
      if i > nreg
        xr(:,i-1)=x(:,i);
      end
    end
  end
else
  xr=zeros(npts,1);
end
return
