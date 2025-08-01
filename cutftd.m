function [fdata,t,ti,tf] = cutftd(fdatao)
%
%  CUTFTD  Plots flight test data and implements manual data cutting for flight test maneuvers.  
%
%  Usage: [fdata,t,ti,tf] = cutftd(fdatao);
%
%  Description:
%
%    Cuts input flight test data matrix fdatao 
%    according to user input.  
%
%  Input:
%    
%   fdatao = flight data array in standard configuration.
%
%  Output:
%
%    fdata = flight data array cut according to user input.
%        t = time vector corresponding to fdata, s.
%       ti = selected initial time, s.
%       tf = selected final time, s.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      06 Aug 1999 - Created and debugged, EAM.
%      29 Aug 1999 - Fixed input handling so return input exits, EAM.
%      17 Mar 2005 - Added ti and tf outputs, EAM.
%      13 Nov 2007 - Changed dt calculation, EAM.
%      02 Nov 2014 - Updated the code, implemented error checks, EAM.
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
[npts,n]=size(fdatao);
if n < 2
  error('Input fdatao must contain a time vector and at least one data vector'),
end
t=fdatao(:,1)-fdatao(1,1);
dt=t(2)-t(1);
time=[0:dt:(npts-1)*dt]';
t=time;
ti=t(1);
tf=t(npts);
fdata=fdatao;
if n < 4
  jplt=n;
else
  jplt=4;
end
j=jplt;
while j >= 0,
  while j > 0 && j <=n,
    plot(t,fdata(:,j));grid on;
    xlabel('time (s)');ylabel(['Channel ',num2str(j)]);
    title(['Maneuver length = ',num2str(max(t)-min(t)),' s']);
    j=input('\nPlot channel number (0 to cut, -1 to quit) ');
%
%  Carriage return input is the same as 0 to cut.
%
    if isempty(j),
      j=0;
    end
    if j > 0,
      jplt=j;
      jplt=max(1,min(jplt,n));
    end
  end
  if j==0,
%
%  Initial time input.
%
    fprintf('\n\nSelect initial time on the graph ');
    fprintf('\nUse right mouse button for manual input ');
    [ti,y,nb]=ginput(1);
    if nb~=1,
      ti=input('\n\nInput initial time  ');
      tf=input('\nInput final time  ');
    else
%
%  Final time input.
%
      fprintf('\n\nSelect final time on the graph ');
      [tf,y,nb]=ginput(1);
    end
%
%  Initial time data conditioning.
%
    if ti < 0 
      ti=0;
    end
    ti=round(ti/dt)*dt;
    fprintf('\n\nSelected initial time = %f',ti);
    indi=find(time<=ti, 1, 'last' );
%
%  Final time data conditioning.
%
    if tf <= 0 || tf > max(time),
      tf=max(time);
    end
    tf=round(tf/dt)*dt;
    fprintf('\n\nSelected final time = %f \n',tf);
    indf=find(time>=tf, 1 );
%
%  Cut the maneuver.
%
    t=time(indi:indf);
    fdata=fdatao([indi:indf],:);
    j=jplt;
  end
end
%
%  Make time vector start at zero.
%
t=t-t(1);
return
