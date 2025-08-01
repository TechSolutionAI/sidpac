function [ze,xe,npts,xvale,nvale] = edit_data(z,x,xval,xvali,xvalj)
%
%  EDIT_DATA  Edits wind tunnel data points.  
%
%  Usage: [ze,xe,npts,xvale,nvale] = edit_data(z,x,xval,xvali,xvalj);
%
%  Description:
%
%    Edits the data arranged in least squares form
%    z=x*p, where p is the unknown parameter vector.  
%    Outputs are the modified z, x, npts, xval, and nval variables 
%    after editing, named ze, xe, npts, xvale, and nvale, respectively.  
%    Inputs xvali and xvalj are the i and j indices of the
%    array xval corresponding to the independent variable value 
%    whose associated data points are to be removed.  
%    For example, to remove all data points
%    where the third independent variable equals the fourth
%    value in its range of values, xvali=4 and xvalj=3.  
%
%  Input:
%    
%       z = dependent variable vector.
%       x = independent variable array.
%    xval = array of independent variable values.
%   xvali = row number of xval array for the independent variable value 
%           whose associated data points are to be removed.
%   xvalj = column number of xval array for the independent variable value 
%           whose associated data points are to be removed.
%
%  Output:
%
%      ze = edited dependent variable vector.
%      xe = edited independent variable array.
%    npts = number of data points after data editing.
%   xvale = array of independent variable values for the edited data.
%   nvale = nval for the edited data.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      10 Jun 1996 - Created and debugged, EAM.
%      04 Oct 2011 - Removed nval input, EAM.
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
[mval,nvars]=size(xval);
z=z(:,1);
%
%  Keep inputs legal.
%
if xvalj > n
  xvalj=n;
end
if xvalj < 1
  xvalj=1;
end
if xvali > mval
  xvali=mval;
end
if xvali < 1
  xvali=1;
end
%
%  Find indices for which independent variable xvalj
%  is not equal to xval(xvali,xvalj).  These indices are retained
%  in the edited data xe and ze.  
%
tmp=x(:,xvalj);
indx=find(tmp~=xval(xvali,xvalj));
%
%  Keep data points matching selected indices.
%
ze=z(indx);
xe=x(indx,:);
[xvale,nvale]=x_values(xe);
npts=length(ze);
return
