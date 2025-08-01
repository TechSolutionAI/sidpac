function yp = plotfdata(fds,fdindx,ncol,alim,lstd,dv,lfs)
%
%  PLOTFDATA  Makes plots of fdata variables.
%
%  Usage: yp = plotfdata(fds,fdindx,ncol,alim,lstd,dv,lfs);
%
%  Description:
%
%    Makes standard line plots for selected
%    data from the standard fdata array.  
%
%  Input:
%
%      fds = flight data structure in standard configuration.
%   fdindx = vector of indices specifying the column(s) of fdata to plot.
%     ncol = number of columns of plots (optional, default=1).
%     alim = abscissa limits for all plots = [xmin, xmax], 
%            can also include tick mark location specification, e.g. [xmin:xstep:xmax], 
%            (optional, default=[min(t), max(t)]).
%     lstd = standard plot size flag (optional):
%            = 0 to use current plot size (default).
%            = 1 for standard plot size.  
%       dv = axes position and size adjustments in normalized units:
%            [horizontal position change,vertical position change, width change, height change]
%            (optional, default = [0, 0, 0, 0]).
%      lfs = label font size (optional, default=10).
%
%  Output:
%
%       yp = matrix of plotted data column vectors.
%            2D graphics
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      26 Jan 2007 - Created and debugged, EAM.
%      22 Jul 2008 - Modified for multiple plots, EAM.
%      30 Jan 2010 - Added alim input to specify abscissa limits on all plots, EAM.
%      13 Jan 2011 - Added dv input for axes position and size adjustments, EAM.
%      13 Jan 2011 - Added lfs input for label font size, EAM.
%      18 Jul 2011 - Added symbol font labels, individual plot dv capability, EAM.
%      19 Feb 2012 - Added capability to specify x-axis tick locations using alim, EAM.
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
%  Figure setup.
%
clf;
set(gcf,'Units','normalized');
%
%  Label font size.
%
if nargin < 7 || isempty(lfs)
  lfs=10;
else
  lfs=max(1,round(lfs));
end
%
%  Individual axes position and size adjustments.
%
nplts=length(fdindx);
if nargin < 6 || isempty(dv)
  dv=zeros(nplts,4);
end
if size(dv,1)~=nplts
  dv=ones(nplts,1)*dv(1,:);
end
%
%  Plot size.
%
if nargin < 5 || isempty(lstd)
  lstd=0;
end
%
%  Standard plot size.
%
if lstd==1
  set(gcf,'Position',[0.012, 0.055, 0.980, 0.80]);
end
%
%  Get the data.
%
t=fds.t;
fdata=fds.fdata;
%
%  Abscissa limits for the plots.
%
if nargin < 4 || isempty(alim)
  alim=[min(t), max(t)];
else
  alim=cvec(alim)';
%
%  Check for monotonically increasing values in alim.
%
  if any([alim(2:length(alim))-alim(1:length(alim)-1)]<=0)
    alim=[min(alim),max(alim)];
  end
end
%
%  Determine the arrangement of the plots.
%
if nargin < 3 || isempty(ncol)
  ncol=1;
end
nrow=ceil(nplts/ncol);
%
%  Make the plots in the selected arrangement.
%
for i=1:nrow
  for j=1:ncol
    n=(i-1)*ncol + j;
    if n<=nplts
      subplot(nrow,ncol,n),plot(t,fdata(:,fdindx(n)),'LineWidth',1.5),grid on,
%
%  Force specified abscissa limits.
%
      xlim([min(alim),max(alim)]);
      if length(alim) > 2
        set(gca,'XTick',alim);
      end
      ylabel([fds.varlab{fdindx(n)},fds.varunits{fdindx(n)}],'FontSize',lfs),
%
%  Special labels using Greek letters.
%
      if fdindx(n)==2
        ylabel('{\it{\fontname{times}V} } (ft/s)')
      elseif fdindx(n)==3
        ylabel('{\it\beta } (deg)')
      elseif fdindx(n)==4
        ylabel('{\it\alpha } (deg)')
      elseif fdindx(n)==5
        ylabel('{\it{\fontname{times}p} } (deg/s)')
      elseif fdindx(n)==6
        ylabel('{\it{\fontname{times}q} } (deg/s)')
      elseif fdindx(n)==7
        ylabel('{\it{\fontname{times}r} } (deg/s)')
      elseif fdindx(n)==8
        ylabel('{\it\phi } (deg)')
      elseif fdindx(n)==9
        ylabel('{\it\theta } (deg)')
      elseif fdindx(n)==10
        ylabel('{\it\psi } (deg)')
      elseif fdindx(n)==11
        ylabel('{\it{\fontname{times}a}_x } (g)')
      elseif fdindx(n)==12
        ylabel('{\it{\fontname{times}a}_y } (g)')
      elseif fdindx(n)==13
        ylabel('{\it{\fontname{times}a}_z } (g)')
      elseif fdindx(n)==14
        if strcmp(fds.aircraft,'f16')
          ylabel('{\it\delta_s } (deg)')
        else
          ylabel('{\it\delta_e } (deg)')
        end
      elseif fdindx(n)==15
        ylabel('{\it\delta_{\fontname{times}a} } (deg)')
      elseif fdindx(n)==16
        ylabel('{\it\delta_r } (deg)')
      elseif fdindx(n)==17
        ylabel('{\it\delta_f_o } (deg)')
      elseif fdindx(n)==18
        ylabel('{\it\delta_f_i } (deg)')
      elseif fdindx(n)==27
        ylabel('{\itqbar } (lbf/ft^{\fontsize{7}2})')
      elseif fdindx(n)==28
        ylabel('{\itMach}')
      elseif fdindx(n)==29
        ylabel('{\it\rho } (slug/ft^{\fontsize{7}3})')
      elseif fdindx(n)==30
        ylabel('{\it{\fontname{times}h} }  (ft)')
      elseif fdindx(n)==34
        ylabel('{\it\eta} ')
      elseif fdindx(n)==40
        ylabel('{\it\omega_{\fontsize{7}E} } (rev/min)')
      end
%
%  Adjust axes position.
%
      v=get(gca,'Position');
      v=v + dv(n,:);
      set(gca,'Position',v);
%
%  Include the x axis label and tick labels 
%  if this plot is the last one in the column.
%
      if n>nplts-ncol
        xlabel([fds.varlab{1},fds.varunits{1}],'FontSize',lfs),
      else
        set(gca,'XTickLabel',''),
      end
    end
  end
end
yp=fdata(:,fdindx);
return
