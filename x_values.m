function [xval,nval] = x_values(x)
%
%  X_VALUES  Finds the distinct values in each column of a data matrix.  
%
%  Usage: [xval,nval] = x_values(x);
%
%  Description:
%
%    Finds all distinct values contained in the explanatory
%    variable array x and stores the values in array xval.  Output
%    vector nval contains a count of the explanatory variable values.
%
%  Input:
%    
%      x = explanatory variable array.
%
%  Output:
%
%    xval = array of explanatory variable values.
%    nval = vector of explanatory variable value counts.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      21 Sep 1997 - Created and debugged, EAM.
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
%  Find the distinct values for each explanatory variable.
%
xval=zeros(npts,n);
nval=zeros(n,1);
nmax=0;
for j=1:n
  [val,n]=find_val(x(:,j));
  xval([1:n],j)=val;
  nval(j)=n;
  if n > nmax
    nmax=n;
  end
end
xval=xval([1:nmax],:);
return
