function [xmin,tmin,nmin,xmax,tmax,nmax] = finde(x,t)
%
%  FINDE  Finds local extrema of a time series. 
%
%  Usage: [xmin,tmin,nmin,xmax,tmax,nmax] = finde(x,t);
%
%  Description:
%
%    Finds local extrema of input time series x.  
%
%  Input:
%    
%      x = input time series.
%      t = time, s.
%
%  Output:
%
%      xmin = local minima of time series x.
%      tmin = times for local minima xmin.
%      nmin = number of local minima.
%      xmax = local maxima of time series x.
%      tmax = times for local maxima xmax.
%      nmax = number of local maxima.
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      16 Nov 2010 - Created and debugged, EAM.
%      07 Dec 2011 - Separated minima and maxima outputs, EAM.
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
x=cvec(x);
t=cvec(t);
npts=length(x);
%
xmin=zeros(npts,1);
tmin=zeros(npts,1);
nmin=0;
xmax=zeros(npts,1);
tmax=zeros(npts,1);
nmax=0;
%
%  Include the initial point as both 
%  the first maxima and minima.
%
nmin=nmin+1;
xmin(nmin)=x(1);
tmin(nmin)=t(1);
nmax=nmax+1;
xmax(nmax)=x(1);
tmax(nmax)=t(1);
%
%  Find maxima.
%
for i=2:npts-1,
  if (x(i-1)<x(i)) && (x(i)>x(i+1))
    nmax=nmax+1;
    xmax(nmax)=x(i);
    tmax(nmax)=t(i);
%
%  Skip the previous maxima if it is local 
%  between two others that are higher.
%
    if nmax>2
      if (xmax(nmax)>xmax(nmax-1)) && (xmax(nmax-1)<xmax(nmax-2))
        xmax(nmax-1)=xmax(nmax);
        tmax(nmax-1)=tmax(nmax);
        nmax=nmax-1;
      end
    end
  end
%
%  Find minima.
%
  if (x(i-1)>x(i)) && (x(i)<x(i+1))
    nmin=nmin+1;
    xmin(nmin)=x(i);
    tmin(nmin)=t(i);
%
%  Skip the previous minima if it is local 
%  between two others that are lower.
%
    if nmin>2
      if (xmin(nmin)<xmin(nmin-1)) && (xmin(nmin-1)>xmin(nmin-2))
        xmin(nmin-1)=xmin(nmin);
        tmin(nmin-1)=tmin(nmin);
        nmin=nmin-1;
      end
    end
  end
end
%
%  Add the last data point as
%  both the last maxima and minima.
%
nmin=nmin+1;
xmin(nmin)=x(npts);
tmin(nmin)=t(npts);
%
nmax=nmax+1;
xmax(nmax)=x(npts);
tmax(nmax)=t(npts);
%
%  Trim the extrema vectors. 
%
xmin=xmin(1:nmin);
tmin=tmin(1:nmin);
%
xmax=xmax(1:nmax);
tmax=tmax(1:nmax);
return
