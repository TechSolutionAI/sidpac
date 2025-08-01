function [x,ap] = gsdcompose(xo,G,sindx)
%
%  GSDCOMPOSE  Decomposes Gram-Schmidt orthogonal functions into original functions.  
%
%  Usage: [x,ap] = gsdcompose(xo,G,sindx);
%
%  Description:
%
%    Decomposes a set of orthogonal function column vectors in matrix xo, 
%    generated using a forward Gram-Schmidt vector orthogonalization,
%    into the original function vectors in columns of matrix x.  
%    The matrix ap contains column vectors of parameters that 
%    represent the mapping from each orthogonal function selected
%    by the index vector sindx from the matrix xo, to the 
%    original functions in the columns of matrix x.  
%    The relationship between x and xo is given by:
%
%                   xo(:,sindx)=x*ap;
%    or
%                   xo(:,sindx(j))=x*ap(:,j);
%
%    The transformation matrix G comes from the orthogonalization routine gsorth.m.  
%    This routine works for real or complex data.  
%
%  Input:
%    
%      xo = matrix of orthogonal function column vectors.
%       G = matrix of orthogonalization constants.
%   sindx = vector of indices for the orthogonal functions to be decomposed.
%
%  Output:
%
%       x = matrix of original function column vectors.
%      ap = matrix of decomposition parameters.  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     04 Feb 2013 - Created and debugged, EAM.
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
[npts,n]=size(xo);
%
%  Check the index vector sindx.
%
sindx=round(sindx);
if any(sindx < 1)
  error('Incorrect specification of sindx'),
end
%
%  Check for non-orthogonality. 
%
ztol=1.0e-08;
xotxo=zeros(n,n);
m=n;
for i=1:n,
  for j=i+1:n,
    xotxo(i,j)=xo(:,i)'*xo(:,j);
%
%  For every pair of non-orthogonal functions, record the 
%  index of the latest one as the maximum orthogonal function 
%  index, m.
%
    if xotxo(i,j) > ztol
      if j <= m
        m=j-1;
      end
%      fprintf('\n Non-orthogonal measure: ');
%      fprintf(' xo(:,%2i) ''* xo(:,%2i) = %13.6e \n\n',i,j,xotxo(i,j));
    end
  end
end
if any(sindx > m)
  error('Non-orthogonal function selected'),
end
%
%  Regenerate original functions from the orthogonal functions.
%
G=G([1:m],[1:m]);
x=xo(:,[1:m])*G;
%
%  Transformation mapping from orthogonal functions to original functions.  
%
ap=inv(G);
%
%  Decomposition of selected orthogonal functions into original functions.
%
ap=ap(:,sindx);
%
%  Trim the outputs to reflect the number of functions retained.
%
nkf=max(sindx);
x=x(:,[1:nkf]);
ap=ap([1:nkf],:);
return
