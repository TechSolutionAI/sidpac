function [xp,inc] = compreg(x,ip)
%
%  COMPREG  Computes regressors of ordinary polynomial functions.  
%
%  Usage: [xp,inc] = compreg(x,ip);
%
%  Description:
%
%    Computes ordinary polynomial regressors defined by x and ip. 
%    Vector ip specifies the powers of the data contained 
%    in columns of x.  Each integer element of vector ip
%    specifies the exponent for the corresponding column of x,
%    where least significant digit to most significant digit 
%    corresponds to the columns of matrix x in order.  
%    If an element of ip specifies a non-zero exponent for a 
%    column of x that does not exist, the corresponding column
%    of xp is set to zero.  Indices of the non-zero columns
%    are saved in output inc.  
%
%  Input:
%    
%      x = matrix of explanatory variable vectors.
%     ip = vector of integers indicating powers of the columns of x
%          for each polynomial term.
%
%  Output:
%
%     xp = matrix of ordinary polynomial regressors generated
%          from x according to ip.  
%    inc = indices of zero columns of xp.  
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      16 Sep 2013 - Created and debugged, EAM.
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
[npts,nvar]=size(x);
nterms=length(ip);
%
%  Generate the matrix of ordinary polynomial functions.
%
xp=ones(npts,nterms);
inc=[1:nterms]';
for i=1:nterms,
  indx=ip(i);
%
%  If this index requires a column of x that doesn't exist,
%  set the corresponding regressor to zero and save 
%  the column index in output inc.
%
  if indx>=10^nvar
    xp(:,i)=zeros(npts,1);
    inc=inc(inc~=i);
  else
    for j=1:nvar,
      ji=round(rem(indx,10));
      if ji~=0
        xp(:,i)=xp(:,i).*(x(:,j).^ji);
      end
      indx=floor(indx/10);
    end
  end
end
return
