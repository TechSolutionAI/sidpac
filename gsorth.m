function [xo,G,m] = gsorth(x,nof)
%
%  GSORTH  Generates orthogonal functions using Gram-Schmidt orthogonalization.  
%
%  Usage: [xo,G,m] = gsorth(x,nof);
%
%  Description:
%
%    Orthogonalizes a set of vectors in matrix x, 
%    using a forward Gram-Schmidt vector orthogonalization
%    technique.  The output m contains the number of 
%    orthogonal functions with orthogonality intact  
%    for all preceding orthogonal functions.
%    If the optional input nof is provided, then 
%    the first nof columns of x are assumed to be 
%    orthogonalized already, and the remaining columns 
%    of x are orthogonalized relative to x(:,[1:nof]). 
%    The relationship between x and xo is given by:
%
%                   x=xo*G;
%    and
%                   xo=x*inv(G);
%    with
%                   G=eye(n,n) + gamma(k,j).';
%     
%    where n=size(x,2) and gamma(k,j) is the orthogonalization
%    constant for the kth orthogonal function relative to 
%    the jth previously-generated orthogonal function.  
%    This routine works for real or complex data.  
%
%  Input:
%    
%      x = matrix of column vectors.
%    nof = number of orthogonalized columns in x (optional, default=1).  
%
%  Output:
%
%     xo = matrix of orthogonal column vectors.
%      G = matrix of orthogonalization constants.
%      m = maximum usable orthogonal function index.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     03 Sep 2001 - Created and debugged, EAM.
%     20 Sep 2002 - Added m output, EAM.
%     17 Dec 2002 - Added optional nof input, EAM.
%     18 Dec 2009 - Modified to work with real or complex data, EAM.
%     04 Feb 2013 - Changed output and notation to match published works, EAM.
%     06 Feb 2015 - Added check on nof and streamlined xo calculations, EAM.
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
%  Check for the nof input.
%
if nargin < 2 || isempty(nof)
  nof=1;
end
%
%  Number of orthogonal functions nof is at least 1 to start.
%
nof=max(1,round(nof));
%
%  Start with the prior orthogonal basis.  If 
%  nof input is omitted, the first column of x 
%  is the first orthgonal vector.  
%
xo=x;
%
%  Finished if n <= nof.
%
if n > nof
%
%  Loop to orthogonalize the kth vector
%  with respect to all the previously 
%  orthogonalized vectors.  
%
  gamma=zeros(n,n);
%
%  Loop on number of vectors in x.
%
  for k=nof+1:n,
%
%  Loop on past orthogonalized vectors.
%
    for j=1:k-1,
      gamma(k,j)=(xo(:,j)'*x(:,k))/(xo(:,j)'*xo(:,j));
    end
    xo(:,k)=x(:,k)-xo(:,[1:k-1])*gamma(k,[1:k-1]).';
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
%        fprintf('\n Non-orthogonal measure: ');
%        fprintf(' xo(:,%2i) ''* xo(:,%2i) = %13.6e \n\n',i,j,xotxo(i,j));
      end
    end
  end
end
%
%  Transformation matrix.
%
G=eye(n,n) + gamma.';
return
