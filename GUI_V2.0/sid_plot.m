%
%  SID_PLOT  Draws a plot of GUI plot data.
%
%  Calling GUI: sid_gui.m
%
%  Usage: sid_plot;
%
%  Description:
%
%    Draws a labeled plot of GUI plot data.
%
%  Input:
%
%    handles.data.xp = abscissa vector.
%    handles.label.xp = xp axis label.
%    handles.units.xp = xp units.
%
%    handles.data.yp = ordinate vector(s).
%    handles.label.yp = yp axis label. 
%    handles.units.yp = yp units.
%
%  Output:
%
%    2-D plot
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      12 Jan 2004 - Created and debugged, EAM.
%      27 Dec 2005 - Updated to include hold capability, EAM.
%      29 Mar 2011 - Turned off Latex interpreter for axis labels, EAM.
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
xp=handles.data.xp;
yp=handles.data.yp;
%
%  Check for data length mismatch.
%
if length(xp)~=size(yp,1) 
  return
end
%
%  Check the grid status.
%
if strcmp(get(gca,'XGrid'),'on')
  lgrid=1;
else
  lgrid=0;
end
%
%  Plot data, label axes.  Plot modulus 
%  of complex numbers.
%
if isreal(yp)
  plot(xp,yp,'Linewidth',1.0)
else
  plot(xp,abs(yp),'Linewidth',1.0)
end
set(gca,'FontUnits','normalized'),
%
%  Label the plot.
%
xlabel([handles.label.xp,handles.units.xp],'Interpreter','none','FontUnits','normalized');
ylabel([handles.label.yp,handles.units.yp],'Interpreter','none','FontUnits','normalized');
%
%  Restore grid status. 
%
if lgrid==1
  grid on
else
  grid off
end
%
%  Display the legend, if hold_popup exists.  
%
if isfield(handles,'hold_popup')
  if get(handles.hold_popup,'Value') > 1
    ylabel(['          ','          '],'FontUnits','normalized');
    legend(handles.leglab);
    set(legend,'Interpreter','none','FontUnits','normalized');
  end
end
%
%  Plot title shows the maneuver length.
%
title(['Data length = ',num2str(max(xp)-min(xp)),handles.units.xp],'FontUnits','normalized');
return
