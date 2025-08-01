function [y,x,npts] = stk_data(yarr,xval,nval)
%
%  STK_DATA  Arranges wind tunnel data for least squares linear regression.  
%
%  Usage: [y,x,npts] = stk_data(yarr,xval,nval);
%
%  Description:
%
%    Arranges data array yarr (e.g., read in by loadasc.m)
%    into a vector of data points arranged in the least squares form
%    y=x*p, where p is the unknown parameter vector.  
%    Input array xval contains the explanatory variable values
%    arranged columnwise for each explanatory variable, and 
%    integer vector nval has an element corresponding to 
%    each explanatory variable which contains the number of values 
%    for that explanatory variable.  
%
%  Input:
%    
%    yarr = array containing data read in by loadasc.m.  
%    xval = array of explanatory variable values.
%    nval = integer vector with an element for each explanatory variable
%           that contains the number of values for that explanatory variable.
%
%  Output:
%
%       y = dependent variable vector.
%       x = explanatory variable array.
%    npts = number of points.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      27 Sep 1997 - Created and debugged, EAM.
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
[m,n]=size(yarr);
nvar=length(nval);
if m~=nval(1)
  error('Explanatory variable value number mismatch')
end
%
%  Assemble y and the first column of x.
%
y=yarr(:,1);
x=xval([1:nval(1)],1);
for j=2:n,
  y=[y;yarr(:,j)];
  x=[x;xval([1:nval(1)],1)];
end
npts=length(y);
if nvar>1,
  for i=2:nvar,
%
%  Determine block size for the current (ith) explanatory variable.
%
    nblk=1;
    for j=1:i-1,
      nblk=nblk*nval(j);
    end
%
%  Create a column with one cycle of the current (ith)
%  explanatory variable, which has one block length
%  for each distinct value.  
%
    tmp=xval(1,i)*ones(nblk,1);
    for k=2:nval(i),
      tmp=[tmp;xval(k,i)*ones(nblk,1)];
    end
%
%  Concatenate cycles of the current (ith) explanatory variable
%  to cover the entire set of data points. 
%
    xcol=tmp;
    for ki=2:round(npts/length(tmp)),
      xcol=[xcol;tmp];
    end
%
%  Append the current (ith) explanatory variable values to x.
%
    x=[x,xcol];
  end
end
[m,n]=size(x);
if npts~=m,
  error('y to x number of points mismatch');
end
return
