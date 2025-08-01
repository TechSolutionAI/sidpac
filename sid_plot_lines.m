%
%  SID_PLOT_LINES  Defines standard SIDPAC plot line characteristics.
%
%  Usage: sid_plot_lines;
%
%  Description:
%
%    Implements the standard appearance for SIDPAC plots.
%
%  Input:
%
%    None
%
%  Output:
%
%    graphics
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Apr 2004 - Created and debugged, EAM.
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
%  Appearance setup.
%
grid on,
set(get(gca,'Children'),'MarkerSize',8);
set(get(gca,'Children'),'LineWidth',1.5);
if ~isempty(get(gca,'ZTickLabel'))
  set(get(gca,'Children'),'EdgeColor','interp','FaceColor','interp');
end
return
