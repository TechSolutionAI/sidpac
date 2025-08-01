function P = msswp_psd(amp,f,pwr,leglab,lplot)
%
%  MSSWP_PSD  Analytically computes and plots the power spectra of multisine sweeps.  
%
%  Usage: P = msswp_psd(amp,f,pwr,leglab,lplot);
%
%  Description:
%
%    Computes and plots the power spectra of 
%    multisine sweep inputs.  The power spectra are 
%    computed analytically, based on input amplitudes amp, 
%    frequencies f, and normalized input power pwr.  
%    Inputs leglab and lplot are optional.  
%
%  Input:
%
%      amp = input amplitude(s).
%        f = matrix with columns containing frequencies for each input, Hz. 
%      pwr = matrix with columns defining normalized power spectrum for each input.  
%            The sum of the elements in each column of pwr must equal 1.  
%   leglab = matrix or cell structure of legend label rows.
%    lplot = plot flag (optional):
%            = 1 for plots (default).
%            = 0 to skip the plots. 
%
%  Output:
%
%        P = power at the frequencies f, amp^2.
%

%
%    Calls:
%      sid_plot_setup.m
%
%    Author:  Eugene A. Morelli
%
%    History: 
%      10 Jul 2008 - Created and debugged, EAM.
%      11 Jul 2011 - Removed input t, updated plotting, corrected comments, EAM.
%      08 Dec 2012 - Corrected input errors and single input operation, EAM. 
%      11 Dec 2012 - Enhanced to replace msswp_pwr_plot.m, EAM.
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
if isempty(get(0,'CurrentFigure'))
  sid_plot_setup;
else
  clf,
end
%
%  Inputs.
%
[nf,m]=size(f);
if length(amp)~=m
  amp=amp(1)*ones(m,1);
end
if nargin < 3 || isempty(pwr) 
  pwr=zeros(nf,m);
  for j=1:m,
    indx=find(f(:,j)~=0);
    pwr([1:max(indx)],j)=ones(length(indx),1)/length(indx);
  end
end
P=zeros(nf,m);
if size(f,1)~=size(pwr,1) || size(f,2)~=size(pwr,2)
  error('Input size mismatch for f and pwr')
end
%
%  Turn on plotting when the plot flag is not specified.
%
if nargin < 5 || isempty(lplot)
  lplot=1;
end
%
%  MATLAB bar command doesn't work properly, 
%  so make the bar graph using plot commands.  
%
%  colormap('prism');
%  bar(k,P,2),
%
color=['b';'g';'r';'m';'c';'k';'y'];
%
%  Assemble the plot command for each row of f, 
%  including all m inputs.
%
plotstr=['plot('];
for j=1:m,
  plotstr=[plotstr,'[f(i,',num2str(j),');f(i,',num2str(j),')],',...
           '[0;P(i,',num2str(j),')],''',color(j,:),''''];
  if j < m
    plotstr=[plotstr,','];
  else
    plotstr=[plotstr,',''LineWidth'',5),'];
  end
  for i=1:nf,
    P(i,j)=amp(j)*amp(j)*pwr(i,j);
  end
end
%
%  Make the histogram plot.
%
if lplot==1
  for i=1:nf,
    if any(P(i,:))
      eval(plotstr);
    end
    hold on,
  end
  grid on,
  hold off,
%
%  Maximum abscissa value for the plot.
%
%   xmax=ceil(max(max(f)));
%   if xmax==max(max(f))
%     xmax=xmax+1;
%   end
%   axis([0 ceil(max(max(f))) 0 1.2*max(max(P))]),
%
%  Adjust maximum abscissa value, if necessary.
%
  v=axis;
  if v(2)==max(max(f))
    v(2)=0.2*(ceil(v(2)/0.2)+1);
  end
  axis([0 v(2) 0 1.2*v(4)]),
  ylabel('power'),
  xlabel('frequency (Hz)'),
  box on,
%
%  Add the legend, if leglab has been input.
%
  if nargin > 3 && ~isempty(leglab)
    legend(leglab);
  end
end
return
