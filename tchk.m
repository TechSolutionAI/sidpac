function [tc,dt,ti,tf] = tchk(t,lplot)
%
%  TCHK  Makes checks on the time vector t. 
%
%  Usage: [tc,dt,ti,tf] = tchk(t,lplot);
%
%  Description:
%
%    Makes checks on the accuracy and consistency 
%    of the input time vector t.  
%
%  Input:
%    
%      t = time vector, s.
%  lplot = plot flag (optional):
%          = 1 for sampling interval plot.
%          = 0 to skip the plot (default). 
%
%  Output:
%
%    tc = corrected time vector = [0:dt:max(t)]', s.
%    dt = sampling interval, s. 
%    ti = initial time for input vector t, s.
%    tf = final time for input vector t, s. 
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      25 Mar 2018 - Created and debugged, EAM.
%      09 May 2018 - Added ti and tf correction, EAM.
%      10 May 2018 - Added lplot input, EAM.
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
if nargin < 2 || isempty(lplot)
  lplot=0;
end
t=cvec(t);
ti=t(1);
tf=t(end);
%
%  Check final time.
%
if max(t)~=tf
  fprintf('\n\n Final time mismatch: max(t)~=t(end) '),
end
dt=1/round(1/(t(2)-t(1)));
npts=length(t);
%
%  Correct the initial and final times.
%
ticor=round(ti/dt)*dt;
tfcor=round(tf/dt)*dt;
tc=[ticor:dt:tfcor]';
%
%  Check number of data points.
%
if npts~=length(tc)
  fprintf('\n Number of points mismatch: length(t)~=length([min(t):dt:max(t)] '),
else
%
%  Compare corrected time vector to the input time vector.
%  Only make this check if number of data points is correct. 
%
  if norm(t-tc)==0
    fprintf('\n Input t is identical to tc = [0:dt:max(t)]'''),
  else
    fprintf('\n Input t differs from tc = [0:dt:max(t)]'', but lengths match'),
  end
end
%
%  Plot the sampling interval variation. 
%
if lplot==1
  figure(1),sid_plot_setup,
  plot(t(2:end)-t(1:end-1),'LineWidth',1.5),grid on,hold on,
  plot(tc(2:end)-tc(1:end-1),':','LineWidth',1.5),hold off,
  legend('t','corrected t'),
  set(gca,'YLim',[dt-dt/10 dt+dt/10]),
  xlabel('point number'),ylabel('dt'),
end
%
%  Check maximum percent error in sampling intervals 
%  compared to the nominal sampling interval. 
%
[mpe,mi]=max(abs(100*(t(2:end)-t(1:end-1)-dt))/dt);
fprintf('\n\n Nominal dt = %6.4f ',dt),
mpelim=0.02;
if mpe<=mpelim
  fprintf('\n\n Maximum variation in dt is less than %4.2f percent \n\n',mpelim),
else
  fprintf('\n\n Maximum variation in dt is %4.2f percent at index %i \n\n',mpe,mi),
end
return
