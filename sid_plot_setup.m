%
%  SID_PLOT_SETUP  Standard SIDPAC plot set-up.  
%
%  Usage: sid_plot_setup;
%
%  Description:
%
%    Sets up the standard figure and axes for SIDPAC plots.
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
%      sid_plot_grid.m
%      sid_plot_lines.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Apr 2004 - Created and debugged, EAM.
%      13 Nov 2016 - Added call to sid_plot_grid.m, EAM.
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
%  Set up the figure window.
%
clf,
set(gcf,'Units','normalized','Position',[0.491 0.369 0.504 0.557],...
        'NumberTitle','off','Toolbar','none');
%
%  Axes setup.
%
set(gca,'Position',[0.160 0.12 0.775 0.815]);
sid_plot_grid,
%
%  Set standard appearance.
%
sid_plot_lines,
%
%  Display the figure window.
%
figure(gcf),
return
