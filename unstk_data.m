function [zmat,x1,x2] = unstk_data(z,x,xval,nval)
%
%  UNSTK_DATA  Arranges wind tunnel data for 3D plotting.  
%
%  Usage: [zmat,x1,x2] = unstk_data(z,x,xval,nval);
%
%  Description:
%
%    Re-arranges data from least squares form z=x*p, where
%    p is the unknown parameter vector, into two explanatory
%    variable vectors, x1 and x2, and an array for the dependent 
%    variable, zmat.  The rectangular array of data
%    can be plotted directly as a 3D surface in MATLAB.  
%    Input array xval contains the explanatory variable values
%    arranged columnwise for each explanatory variable, and 
%    integer vector nval has an element corresponding to 
%    each explanatory variable which contains the number of values 
%    for that explanatory variable.  
%
%  Input:
%    
%       z = dependent variable vector.
%       x = explanatory variable array.
%    xval = array of explanatory variable values.
%    nval = integer vector with an element for each explanatory variable
%           that contains the number of values for that explanatory variable.
%
%  Output:
%
%    zmat = dependent variable data array.  
%      x1 = data vector for the first explanatory variable.
%      x2 = data vector for the second explanatory variable.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      23 Sep 1997 - Created and debugged, EAM.
%      04 Aug 2009 - Modified for generality using the find command, EAM.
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
[m,n]=size(x);
nvar=length(nval);
if nvar~=2,
  error('Only two explanatory variables can be chosen for a 3D plot')
end
x1=xval([1:nval(1)],1);
x2=xval([1:nval(2)],2);
zmat=zeros(nval(2),nval(1));
for j=1:nval(1)
  indx=find(x(:,1)==x1(j));
  zmat(:,j)=z(indx);
end
return
