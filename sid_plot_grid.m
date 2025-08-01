%
%  SID_PLOT_GRID  Defines standard SIDPAC grid line characteristics.
%
%  Usage: sid_plot_grid;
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
%      13 Nov 2016 - Created and debugged, EAM.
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
%  Reset grid lines for MATLAB versions R2014b and later.
%
if ~verLessThan('matlab','8.4')
  set(gca,'GridAlpha',1.0);
  set(gca,'GridColor',[0.3,0.3,0.3]);
  set(gca,'GridLineStyle',':');
  set(gca,'MinorGridAlpha',1.0);
end
return
