function cmpplot(z,y,t,ylab)
%
%  CMPPLOT  Makes comparison plots for model and measured data.  
%
%  Usage: cmpplot(z,y,t,ylab);
%
%  Description:
%
%    Plots z, y, and z-y residuals versus t.  Plots will be made 
%    in the current figure window, if it exists. 
%
%  Input:
%    
%        y = model vector or matrix.  
%        z = measured vector or matrix.
%        t = time vector.
%     ylab = y axis label (optional).
%
%  Output:
%
%    graphics:
%      2-D plots
%

%
%    Calls:
%      cvec.m
%      sid_plot_setup.m
%      sid_plot_lines.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     08 Sep 2000 - Created and debugged, EAM.
%     29 Oct 2005 - Updated to handle matrices, EAM.
%     12 Dec 2006 - Corrected output formatting, changed name from cmpplt.m 
%                   to cmpplot.m, for consistency, EAM.
%     07 Jan 2013 - Upgraded the plots, EAM.
%     31 Jan 2017 - Updated legend and axis labels, EAM.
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
[npts,no]=size(z);
t=cvec(t);
npts=length(t);
if npts~=size(z,1) || npts ~=size(y,1)
  error('Input data are dimensionally inconsistent')
end
if ~exist('ylab','var') || ~ischar(ylab)
  ylab=[];
end
%
%  Make a new figure window, if necessary.
%
if isempty(get(0,'CurrentFigure'))
  sid_plot_setup;
else
  clf,
end
for j=1:no,
  subplot(2,1,1);plot(t,z(:,j),t,y(:,j),'--');
  sid_plot_lines;
  grid on,xlabel('time (s)'),ylabel(ylab),legend('data','model'),
  subplot(2,1,2);plot(t,z(:,j)-y(:,j),'+');
  grid on,xlabel('time (s)'),ylabel('residuals'),
  if no>1
    fprintf('\n\n Press any key to continue ... '),pause,
  end
end
return
