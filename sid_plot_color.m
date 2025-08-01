%
%  SID_PLOT_COLOR  Defines standard SIDPAC plot line colors.
%
%  Usage: sid_plot_color;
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
%      23 May 2016 - Created and debugged, EAM.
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
%  Set default plot colors for versions 2014b and later.
%
if ~verLessThan('matlab','8.4')
%
%  Set default plot line color order.
%
  co = [0.00 0.00 1.00;
        0.00 0.50 0.00;
        1.00 0.00 0.00;
        0.00 0.75 0.75;
        0.75 0.00 0.75;
        0.75 0.75 0.00;
        0.25 0.25 0.25];
  set(groot,'defaultAxesColorOrder',co);
  clear co;
end
return
