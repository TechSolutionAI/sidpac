%
%  VIS_VIEW  Implements rotation view mode for 3D plots.
%
%  Calling GUI: vis_gui
%
%  Usage: vis_view;
%
%  Description:
%
%    Changes the 3D plot view, according to user input.
%
%  Input:
%
%    None
%
%  Output:
%
%    graphics:
%      3D plot
%
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      31 Dec  2000 - Created and debugged, EAM.
%      31 May  2009 - Updated for generic use, EAM.
%      28 Jul  2018 - Updated for MATLAB R2014b graphics changes, EAM.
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

%
%  Set button functions.
%
set(guiH.vis_gui,'WindowButtonDownFcn','vis_view_exit;');
set(guiH.vis_gui,'WindowButtonMotionFcn','pt=get(0,''PointerLocation'');');
%
%  Set up for 3D plot.
%
axis vis3d;
%
%  Find the center of the figure.
%
FigPos=get(guiH.axes1,'Position');
center=FigPos(1:2) + FigPos(3:4)/2;
%
%  Center the cursor on the screen.
%
% ssize=get(0,'ScreenSize');
% set(0,'PointerLocation',ssize(1:2)+ssize(3:4)/2);
%
%  Put the cursor at the center of the figure. 
%
set(0,'Units','Normalized');
set(0,'PointerLocation',center);
%
%  Set up for view changing loop. 
%
pt=center;
lcont=1;
[AxAz,AxEl]=view;
k=[2,2];
%
%  View changing loop.  This loop is terminated
%  when lcont=0, which happens on a 
%  right mouse button click in vis_view_exit.m.  
%
while lcont>0,
%
%  View position control by cursor position.
%
  stick=center-pt;
%
%  Implement azimuth and elevation changes.
%
  if abs(stick(1))>0.01
    AxAz=AxAz+k(1)*stick(1);
  end
  if abs(stick(2))>0.01
    AxEl=AxEl+k(2)*stick(2);
  end
  view(AxAz,AxEl);
  drawnow;
end
%
%  Clean up workspace variables. 
%
clear FigPos center ssize stick pt lcont k;
return
