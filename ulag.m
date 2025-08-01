function ul = ulag(u,t,lag)
%
%  ULAG  Applies a selected time shift to a time series.  
%
%  Usage: ul = ulag(u,t,lag);
%
%  Description:
%
%    Computes the lagged column vector time histories for the
%    input matrix of column vector time histories u, using 
%    the elements of vector lag for the individual time lags.
%    The time lags can be positive (ul lags u) or negative (ul leads u).
%
%  Input:
%
%      u = matrix of column vector time histories.
%      t = time vector.
%    lag = vector of time delays, where lag(j) 
%          is the lag for the jth input column vector.
%
%  Output:
%
%     ul = matrix of lagged column vector time histories.
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      28 Mar 1996 - Created and debugged, EAM.
%      29 May 2003 - Changed conditional statement to switch 
%                    on the sign of lag(j) instead of nlag, to 
%                    fix nlag=0 behavior, EAM.
%      29 Oct 2007 - Added error checks on input lag, EAM.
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
[npts,ni]=size(u);
ul=u;
uxl=u;
dt=t(2)-t(1);
%
%  Make sure lag has the right number of elements
%  and each lag value is valid.  
%
if length(lag) < ni
  lag=cvec(lag);
  nl=length(lag);
  lag=[lag;lag(nl)*ones(ni-nl,1)];
end
maxlag=(max(t)-min(t))*ones(ni,1);
lag=min(maxlag,max(lag,-maxlag));
%
%  Loop on the number of vectors to be lagged.
%
for j=1:ni,
%
%  Compute integral number of sample time step shifts.
%
  nlag=abs(fix(lag(j)/dt));
  if lag(j) >= 0
%
%  Integral sample time delayed vector.
%
    ul([1+nlag:npts],j)=u([1:npts-nlag],j);
    ul([1:nlag],j)=u(1,j)*ones(nlag,1);
%
%  Additional sample time delayed vector for interpolation.
%
    uxl([1+nlag+1:npts],j)=u([1:npts-nlag-1],j);
    uxl([1:nlag+1],j)=u(1,j)*ones(nlag+1,1);
  else
%
%  Integral sample time advanced vector.
%
    ul([1:npts-nlag],j)=u([1+nlag:npts],j);
    ul([npts-nlag+1:npts],j)=u(npts,j)*ones(nlag,1);
%
%  Additional sample time advanced vector for interpolation.
%
    uxl([1:npts-nlag-1],j)=u([1+nlag+1:npts],j);
    uxl([npts-nlag:npts],j)=u(npts,j)*ones(nlag+1,1);
  end
%
%  Compute and implement the fractional sample time delay.
%
  dlag=abs(lag(j)/dt) - nlag;
  ul(:,j)=ul(:,j)+dlag*(uxl(:,j)-ul(:,j));
end
return
