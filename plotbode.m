function plotbode(w,mag,ph)
%
%  PLOTBODE  Draws Bode plots.
%
%  Usage: plotbode(w,mag,ph);
%
%  Description:
%
%    Draws a conventional Bode plot for the 
%    frequency range defined by input frequency 
%    vector w in rad/s.
%
%  Input:
%
%      w = frequency vector, rad/s.
%    mag = transfer function magnitude vector or matrix, dB.
%     ph = transfer function phase vector or matrix, deg.
%
%  Output:
%
%    graphics:
%      Bode plot
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Nov 1996 - Created and debugged, EAM.
%      12 Dec 2006 - Changed name from bodeplt.m 
%                    to plotbode.m, for consistency, EAM.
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
subplot(2,1,1), semilogx(w,mag,'LineWidth',1.5)
%
%  No tick labels on the upper plot.
%
set(gca,'XTickLabel','')
title('Bode Plot');
ylabel('magnitude, dB');
set(gca,'FontSize',9)
grid on;
subplot(2,1,2), semilogx(w,ph,'LineWidth',1.5)
xlabel('frequency (rad/s)');
ylabel('phase, deg');
set(gca,'FontSize',9)
%
%  Move the lower plot up.  
%
pltPos=get(gca,'Position');
pltPos(2)=pltPos(2)+0.04;
set(gca,'Position',pltPos);
grid on;
return
