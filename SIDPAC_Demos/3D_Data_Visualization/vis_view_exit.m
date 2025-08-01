%
%  VIS_VIEW_EXIT  Exits the rotation view mode.  
%
%  Calling GUI: vis_gui
%
%  Usage: vis_view_exit;
%
%  Description:
%
%    Exits from rotation view mode on right button click, 
%    zooms in on left button click, zooms out on shift+left button click.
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
%  Find which mouse button was pressed.
%
stype=get(guiH.vis_gui,'SelectionType');
%
%  Zoom in for a left button click.  
%  Zoom out for a shift + left button click.  
%
if strcmp(stype,'normal')
  zoom(10/9);
elseif strcmp(stype,'extend')
  zoom(9/10);
elseif strcmp(stype,'alt')
%
%  Kick out of the view changing loop, 
%  stop finding the current point in the figure window,
%  reset the WindowButtonDownFcn for the figure window, 
%  then restore the original 3D plot.
%
  lcont=0;
  set(guiH.vis_gui,'WindowButtonDownFcn','');
  set(guiH.vis_gui,'WindowButtonMotionFcn','');
end
clear stype;
return
