%
%  OF_MDOE_DEMO  Demonstrates orthogonal function modeling with static experiment design.
%
%  Usage: of_mdoe_demo;
%
%  Description:
%
%    Demonstrates orthogonal function
%    modeling using program offit.m applied to 
%    Modern Design Of Experiments (MDOE) and 
%    One Factor At a Time (OFAT) experimental data.  
%
%  Input:
%
%    None
%
%  Output:
%
%    2D plots
%    3D plots
%

%
%    Calls:
%      normx.m
%      plotsurf.m
%      offit.m
%      comfun.m
%      model_disp.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      04 Jan 2001 - Created and debugged, EAM. 
%      09 Nov 2010 - Updated plots and added oscillation check, EAM.
%      01 Mar 2012 - Updated plots and corrected error in the oscillation check, EAM.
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
fprintf('\n\n Multivariate Orthogonal Function Modeling Demo ')
close all;
if exist('ifmc','var')~=1
  clear;
  fprintf('\n\n Loading example data...')
  load 'of_mdoe_demo_data.mat'
  pause(0.5);
end
%
%  Set up figure window.
%
FgH=figure('Units','normalized',...
           'Position',[0.5024 0.3857 0.4833 0.5181],...
           'Color',[0.8 0.8 0.8],...
           'Name','Orthogonal Function Modeling',...
           'NumberTitle','off',...
           'Tag','Fig1');
%
%  Axes for plotting.
%
AxH=axes('Box','on',...
         'Units','normalized',...
         'Position',[.15 .15 .75 .8],...
         'XGrid','on', 'YGrid','on',...
         'Tag','Axes1');
%
%  Set up the data matrices and output labeling.
%
switch ifmc
  case 1,
    zlbl='CD';
    z=cd;
    zp=cdp;
    sig2=sig2d;
  case 2,
    zlbl='CL';
    z=cl;
    zp=clp;
    sig2=sig2l;
  case 3,
    zlbl='CM';
    z=cm;
    zp=cmp;
    sig2=sig2m;
end
xmin=min(x);
xmax=max(x);
plot3(x(:,1),x(:,2),z,'bx','MarkerSize',8,'LineWidth',1.5);
hold on,
plot3(xp(:,1),xp(:,2),zp,'ro','MarkerSize',6,'LineWidth',1.5);
hold off,
legend('Modeling Data','Prediction Data'),
xlabel('alpha  (deg)')
ylabel('mach'),set(gca,'YTick',[0.65:0.05:0.85]),
zlabel(zlbl),
grid on;
v=axis;
axis([1.5 4 0.65 0.85 v(5) v(6)]);
axis vis3d
fprintf('\n\n The figure shows a plot of the data'),
fprintf('\n for MDOE subspace 2. '),
fprintf('\n\n Press any key to continue ... '),pause,
if offlg==1
  fprintf('\n\n The model for the dependent variable is identified')
  fprintf('\n in terms of orthogonal functions generated from the ')
  fprintf('\n explanatory variable data.  The method for generating')
  fprintf('\n the orthogonal functions will be demonstrated now.')
  fprintf('\n\n Press any key to continue ... '),pause,
  fprintf('\n\n The first orthogonal function p1 is chosen')
  fprintf('\n as a vector of ones, p1=ones(length(z),1).')
  p1=ones(length(rn),1);
  fprintf('\n The next orthogonal function is chosen to be similar ')
  fprintf('\n to the first explanatory variable (alpha) raised to the ')
  fprintf('\n first power, so p2=x(:,1).*p1.  But p2 will not in ')
  fprintf('\n general be orthogonal to p1, so we adjust p2 to force the ')
  fprintf('\n orthogonality using p2=alpha.*p1 - gam21*p1, where ')
  fprintf('\n gam21 is a scalar to be found.  Multiplying the last ')
  fprintf('\n expression by p1 transpose on both sides and using the')
  fprintf('\n orthogonality condition p1''*p2=0, we can solve for\n')
  fprintf('\n gam21 as:') 
  fprintf('\n\n gam21=(p1''*(x(:,1).*p1))/(p1''*p1) \n')
  gam21=(p1'*(x(:,1).*p1))/(p1'*p1),
  fprintf('\n Press any key to continue ... '),pause,
  fprintf('\n\n Now that gam21 is known, p2 can be computed from')
  fprintf('\n p2=x(:,1).*p1-gam21*p1.  Note that the term gam21*p1 ')
  fprintf('\n removes the part of p2 that is along the p1 direction, ')
  fprintf('\n so p2 is now orthogonal to p1, and p1''*p2 should be zero.')
  p2=x(:,1).*p1-gam21*p1;
  fprintf('\n\n The inner product of p1 and p2 is: \n\n')
  p1_transpose_times_p2=p1'*p2,
  fprintf('\n which is numerically zero.')
  fprintf('\n\n Press any key to continue ... '),pause,
  plot(rn,[p1,p2]),grid on;legend('p1','p2');
  fprintf('\n\n The figure shows a plot of orthogonal polynomials p1 and p2.\n')
  fprintf('\n In this simple case, p2 (based on alpha to the first power)')
  fprintf('\n has been made orthogonal to a p1 (a constant vector of ones)')
  fprintf('\n by removing a constant bias from the alpha values in x(:,1).')
  fprintf('\n\n Press any key to continue ... '),pause,
  fprintf('\n\n The procedure can be continued using arbitrary multiplications')
  fprintf('\n of the explanatory variables.  For example, if the next ')
  fprintf('\n orthogonal function is to be similar to alpha.*mach, then')
  fprintf('\n we write p3=x(:,2).*p2-gam32*p2-gam31*p1.  The scalars gam32')
  fprintf('\n and gam31 are found by multiplying both sides of the last')
  fprintf('\n equation by p2 transpose and p1 transpose, respectively, and ')
  fprintf('\n invoking the orthogonality conditions that p2''*p3=0,\n')
  fprintf('\n p2''*p1=0, p1''*p3=0, and p1''*p2=0:\n\n')
  gam32=(p2'*(x(:,2).*p2))/(p2'*p2),
  gam31=(p1'*(x(:,2).*p2))/(p1'*p1),
  fprintf('\n\n Press any key to continue ... \n'),pause,
  fprintf('\n\n Now that gam32 and gam31 are known, p3 can be computed from')
  fprintf('\n p3=x(:,2).*p2-gam32*p2-gam31*p1.  Again, the terms gam32*p2 ')
  fprintf('\n and gam31*p1 remove the parts of p3 that are along the p2 ')
  fprintf('\n and p1 directions, so p1, p2, and p3 are mutually orthogonal.')
  fprintf('\n Arranging p1, p2, and p3 as columns of a matrix P, and then')
  fprintf('\n computing P''*P, the orthogonality of p1, p2, and p3')
  fprintf('\n is demonstrated:\n')
  p3=x(:,2).*p2-gam32*p2-gam31*p1;
  P_transpose_times_P=[p1,p2,p3]'*[p1,p2,p3],
  fprintf('\n where the diagonal elements of the matrix above are the ')
  fprintf('\n inner products of the orthogonal functions p1, p2, and p3')
  fprintf('\n with themselves.')
  fprintf('\n\n Press any key to continue ... '),pause,
  plot(rn,[p1,p2,p3]),grid on;legend('p1','p2','p3');
  fprintf('\n\n A plot of orthogonal polynomials p1, p2, and p3 is shown in ')
  fprintf('\n the figure.  Although orthogonal function p3 looks strange,')
  fprintf('\n it has of course been generated by linear combinations of ')
  fprintf('\n ordinary polynomials, just like all the other orthogonal functions.')
  fprintf('\n Using orthogonal functions for the modeling decouples the ')
  fprintf('\n model parameter estimation problem, because each ')
  fprintf('\n modeling function is unique in its ability to explain variations')
  fprintf('\n in the dependent variable, due to the orthogonality.')
  fprintf('\n This makes it easy to choose which orthogonal modeling function(s)')
  fprintf('\n should be included as part of the model.  Subsequently, each retained')
  fprintf('\n orthogonal modeling function can be easily decomposed into ordinary')
  fprintf('\n polynomial functions (from which they came), to arrive finally')
  fprintf('\n at a multivariate polynomial model in the explanatory variables.')
  fprintf('\n\n Press any key to continue ... '),pause,
end
fprintf('\n\n Now run program offit with input parameters nord and maxord,')
fprintf('\n which are the maximum explanatory variable orders for')
fprintf('\n each individual orthogonal function modeling term, and the')
fprintf('\n maximum order for each term, respectively.\n')
nord,maxord,
fprintf('\n For example, an orthogonal function similar to alpha.*mach.^3 ')
fprintf('\n would be an allowable term, but not mach.^5 (which ')
fprintf('\n exceeds maximum order for explanatory variable')
fprintf('\n number 2, nord(2)=3), and not (alpha.^3).*(mach.^3) (which ')
fprintf('\n exceeds maximum total order for each term, maxord=5).')
fprintf('\n\n Press any key to continue ... '),pause,
[y,ap,iap,s2ap,pse]=offit(x,z,nord,maxord,sig2);
fprintf('\n\n Press any key to continue ... '),pause,
clf;
fprintf('\n\n In the figure, measured output ')
fprintf('\n data is marked with blue x, and the fitted ')
fprintf('\n model is plotted as a smooth surface. The fit can be')
fprintf('\n examined more thoroughly using the Rotate 3D button ')
fprintf('\n on the figure window toolbar.')
plot3(x(:,1),x(:,2),z,'bx','MarkerSize',8,'LineWidth',1.5);
hold on,
plot3(xp(:,1),xp(:,2),zp,'ro','MarkerSize',6,'LineWidth',1.5);
xlabel('alpha  (deg)')
ylabel('mach')
zlabel(zlbl)
grid on;
v=axis;
axis([1.5 4 0.65 0.85 v(5) v(6)]);
Y=plotsurf(xmin,xmax,ap,iap,'alpha (deg)','mach',zlbl);
hold off
axis vis3d
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n Plot the residuals = measured output minus model output')
res=z-y;
plot(rn,res,'r+','MarkerSize',10,'LineWidth',1.5),ylabel('residuals'),xlabel('data point'),grid on;
fprintf('\n\n Notice that the residuals are nearly white noise, indicating')
fprintf('\n that the model has captured the functional dependence.')
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n The identified multivariate polynomial model is described by vector ap,')
fprintf('\n which holds the parameter estimates for each term in the model,')
fprintf('\n and vector iap, which indicates the form of each model term.')
fprintf('\n Elements of vector iap hold the integer powers of the explanatory')
fprintf('\n variables for each term in the identified model.  For example,')
fprintf('\n iap(3)=12 means the third model term has the form ap(3)*mach*alpha^2. ')
fprintf('\n Notice that the exponent of the first explanatory variable')
fprintf('\n is in the ones place of iap(3), and the exponent of the ')
fprintf('\n second explanatory variable is in the tens place ')
fprintf('\n (and so on if there were more explanatory variables).')
fprintf('\n The identified multivariate polynomial model for the 7 retained ')
fprintf('\n orthogonal functions is defined by:')
for i=1:length(ap),
  if i>9
    fprintf('\n  ap(%1.0f) = %11.3e',i,ap(i))
    fprintf('   iap(%1.0f) = %3i',i,iap(i))
  else
    fprintf('\n  ap(%1.0f) =  %11.3e',i,ap(i))
    fprintf('   iap(%1.0f) =  %3i',i,iap(i))
  end
end
model_disp(ap,sqrt(s2ap),iap,{'alpha';'mach'});
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n Prediction points')
yp=comfun(xp,ap,iap);
subplot(2,1,1);plot(rnp,zp,'bx',rnp,yp,'go','MarkerSize',7,'LineWidth',1.5);legend('Measured Data','Model Prediction');
set(gca,'XTick',[1:1:length(rnp)]),
xlabel('prediction data point'),ylabel(zlbl),grid on;
subplot(2,1,2);plot(rnp,zp-yp,'ro','MarkerSize',7,'LineWidth',1.5);
set(gca,'XTick',[1:1:length(rnp)]),
xlabel('prediction data point'),grid on;
hold on;
plot(rnp,2*sqrt(pse)*ones(length(rnp),1),'b','LineWidth',2)
plot(rnp,-2*sqrt(pse)*ones(length(rnp),1),'b','LineWidth',2)
legend('Prediction Error','95% Confidence Interval');
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n Now check the identified model for oscillatory behavior '),
fprintf('\n using a fine mesh of angle of attack and Mach number.'),
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Check for model oscillations, using a 
%  fine mesh in alpha, coarse mesh in Mach number.
%
nint=[200,10];
zf=zeros(prod(nint),1);
xf=zeros(prod(nint),2);
for i=1:nint(1),
  for j=1:nint(2),
    xf(j+(i-1)*nint(2),:)=[xmin(1)+(i-1)*((xmax(1)-xmin(1))/(nint(1)-1)),...
                           xmin(2)+(j-1)*((xmax(2)-xmin(2))/(nint(2)-1))];
    zf(j+(i-1)*nint(2))=comfun(xf(j+(i-1)*nint(2),:),ap,iap);
  end
end
clf,
plot3(xf(:,1),xf(:,2),zf,'bx','MarkerSize',4,'LineWidth',1.5);
xlabel('alpha (deg)')
ylabel('mach')
zlabel(zlbl)
grid on,axis vis3d,
hold on,
plotsurf(xmin,xmax,ap,iap,'alpha (deg)','mach',zlbl);
hold off
fprintf('\n\n This plot shows model values computed for a coarse mesh ')
fprintf('\n in Mach number and a fine mesh in angle of attack.')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Check for model oscillations, using a 
%  coarse mesh in alpha, fine mesh in Mach number.
%
nint=[10,200];
zf=zeros(prod(nint),1);
xf=zeros(prod(nint),2);
for i=1:nint(1),
  for j=1:nint(2),
    xf(j+(i-1)*nint(2),:)=[xmin(1)+(i-1)*((xmax(1)-xmin(1))/(nint(1)-1)),...
                           xmin(2)+(j-1)*((xmax(2)-xmin(2))/(nint(2)-1))];
    zf(j+(i-1)*nint(2))=comfun(xf(j+(i-1)*nint(2),:),ap,iap);
  end
end
clf,
plot3(xf(:,1),xf(:,2),zf,'bx','MarkerSize',4,'LineWidth',1.5);
xlabel('alpha (deg)')
ylabel('mach')
zlabel(zlbl)
grid on,axis vis3d,
hold on,
plotsurf(xmin,xmax,ap,iap,'alpha (deg)','mach',zlbl);
hold off
fprintf('\n\n This plot shows model values computed for a fine mesh ')
fprintf('\n in Mach number and a coarse mesh in angle of attack.')
fprintf('\n\n No oscillatory behavior is seen.  This is the result of ')
fprintf('\n identifying a parsimonious model using multivariate orthogonal ')
fprintf('\n functions and the predicted squared error metric.  '),
fprintf('\n\n\n End of demonstration \n\n')
return
