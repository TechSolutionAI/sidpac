function [xi,sv] = misvd(x,svlim,lmsg)
%
%  MISVD  Computes robust matrix inverse using singular value decomposition.  
%
%  Usage: [xi,sv] = misvd(x,svlim,lmsg);
%
%  Description:
%
%    Computes generalized matrix inverse of input matrix x
%    using the singular value decomposition.  The inverse of singular or 
%    non-square x matrices are done in the least squares sense.  
%    Input svlim is optional.  
%
%  Input:
%    
%       x = input matrix.
%   svlim = minimum singular value ratio for matrix inversion (optional).
%    lmsg = error message flag (optional):
%           = 0 for no messages
%           = 1 for messages (default)
%
%  Output:
%
%      xi = generalized matrix inverse of x.
%      sv = vector of singular values of x.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      16 May 1997 - Created and debugged, EAM.
%      19 Apr 2000 - Made svlim input optional, EAM. 
%      10 Sep 2008 - Added protection against Inf and NaN in x, EAM.
%      19 Feb 2016 - Added optional error message flag, EAM.
%      22 Apr 2017 - Added protection for zero input matrix, EAM.
%      08 May 2017 - Modified to work for any matrix dimensions, EAM.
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
n=min(size(x));
%
%  Protection against Inf and NaN, 
%  which cannot be handled by the 
%  built-in MATLAB function svd.m.  
%
if any(any(isinf(x))) || any(any(isnan(x)))
  xi=zeros(size(x));
  sv=zeros(n,1);
  return
end
%
%  Check for lmsg input, use default if not provided.  
%
if nargin<3
  lmsg=1;
end
%
%  Check for svlim input, use default if not provided.  
%
if nargin<2
  svlim=max(size(x))*eps;
end
%
[U,S,V]=svd(x,0);
sv=diag(S);
svmax=S(1,1);
% fprintf(1,'\n SINGULAR VALUES: \n');
if abs(svmax) > 0.0
  for j=1:n,
%     fprintf(1,'     singular value %3.0f = %13.6e \n',j,S(j,j));
    if S(j,j)/svmax < svlim 
      S(j,j)=0.0;
      if lmsg==1
        fprintf(1,' SINGULAR VALUE %3.0f DROPPED \n',j);
      end
    else
      S(j,j)=1/S(j,j);
    end
  end
end
xi=V*S'*U';
return
