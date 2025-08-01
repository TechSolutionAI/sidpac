function zd = deriva(z,t)
%
%  DERIVA  Smoothed numerical differentiation for arbitrary sampling intervals.  
%
%  Usage: zd = deriva(z,t);
%
%  Description:
%
%    Computes smoothed derivatives of measured time series 
%    by differentiating a local quadratic least-squares fit 
%    to the set of points consisting of each data point 
%    and its four nearest neighboring points.  This routine works 
%    for arbitrary sampling intervals in the time vector t.
%
%  Input:
%    
%     z = vector or matrix of measured time series.
%     t = vector of sampling times, s.
%
%  Output:
%
%    zd = vector or matrix of smoothed time derivatives.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      18 Aug 2014 - Created and debugged, EAM.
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
[m,n]=size(z);
zd=zeros(m,n);
%
%  Put data in column vectors if necessary,
%  and set the number of data points.
%
if m < n
  zd=zd';
  z=z';
  npts=n;
else
  npts=m;
end
%
%  Local least squares polynomial fits to the 
%  noisy measured data to obtain the smooth local derivative. 
%  The process is slightly different near the endpoints 
%  because there are not enough neighboring points on one side.
%
for j=1:size(z,2),
%
%  Initial points.
%
  ti=t(1:5)-t(1);
  xi=[ones(5,1),ti,ti.*ti];
  zi=z([1:5],j);
  [yi,p,crb]=lesq(xi,zi);
  zd(1,j)=p(2);
  zd(2,j)=p(2) + 2*p(3)*(t(2)-t(1));
%
%  Interior points.
%
  for i=3:npts-2,
    ti=[t(i-2)-t(i),t(i-1)-t(i),0,t(i+1)-t(i),t(i+2)-t(i)]';
    xi=[ones(5,1),ti,ti.*ti];
    zi=z([i-2:i+2],j);
    [yi,p,crb]=lesq(xi,zi);
    zd(i,j)=p(2);
  end
%
%  Final points.
%
  ti=t(npts-4:npts)-t(npts);
  xi=[ones(5,1),ti,ti.*ti];
  zi=z([npts-4:npts],j);
  [yi,p,crb]=lesq(xi,zi);
  zd(npts,j)=p(2);
  zd(npts-1,j)=p(2) + 2*p(3)*(t(npts-1)-t(npts));
end
%
%  Switch data back to original form, if necessary.
%
if m < n
  zd=zd';
end
return
