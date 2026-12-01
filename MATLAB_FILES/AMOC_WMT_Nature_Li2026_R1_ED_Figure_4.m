%% ########################################################################
%% PLOTTING AMOC STREAMFUNCTION AT INTERMEDIATE LAYER, [ Sv ]
%  IPAv4.2.2 data for 1940-2025, 0-6000 m, annual mean of monthly means
%  SIO Argo  data for 2004-2025, 0-2000 m, annual mean of monthly means
%  Ishiiv731 data for 1955-2025, 0-3000 m, annual mean of monthly means
%  EN4-ESM   data for 1940-2025, 0-5500 m, annual mean of monthly means
%  WOA 2023  data for decadeal,  0-5500 m, annual mean of monthly means
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################
%% EXTENDED DATA FIGURE 4: AMOC NATURE R1, AMOC STRF ######################
% #########################################################################
clc;clear

% #########################################################################
% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction')
load AMOC_Streamfunction_from_WMT_SGroeskamp2019_70N_ATL_G005Bin_V41_ESM_12MON_ANNUAL.mat
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################
% 12. RAPID-AMOC Streamfunction in Depth / Density Coordinate
% Update on 02/02/2026
% #########################################################################
% #########################################################################
% RAPID AMOC v2024.1a 10-day mean
    % RAPID AMOC Depth
    cd('/Users/**/9_AMOC_26N_RAPID/v2024.1a_2004April_2024March/')
    stream_depth_10day = ncread('meridional_transports.nc','stream_depth'); % Streamfunction in depth coordinates
      amoc_depth_10day = ncread('meridional_transports.nc','amoc_depth');   % Maximum of streamfunction evaluated in depth coordinates
           depth_10day = ncread('meridional_transports.nc','depth');        % Depth coordinates

    % RAPID AMOC Density
    stream_sigma_10day = ncread('meridional_transports.nc','stream_sigma0'); % Streamfunction in density coordinates
      amoc_sigma_10day = ncread('meridional_transports.nc','amoc_sigma0');   % Maximum of streamfunction evaluated in sigma0 coordinates
           sigma_10day = ncread('meridional_transports.nc','sigma0');        % Sigma0 coordinates

    % Depth / Sigma0 with the maximum streamfunction
     for year = 1:size(stream_sigma_10day,2)
         AMOC_Rapid_depth0(year,1) = depth_10day(find(amoc_depth_10day(year,1)==squeeze(stream_depth_10day(:,year))),1);
         AMOC_Rapid_sigma0(year,1) = sigma_10day(find(amoc_sigma_10day(year,1)==squeeze(stream_sigma_10day(:,year))),1);
     end
     clear year

    % Correct AMOC Streangth and Sigma0 with the maximum streamfunction
     for year = 1:size(stream_sigma_10day,2)
         amoc_sigma_10day_corr(year,1)     = max(squeeze(stream_sigma_10day(131:631,year))); % 26.6/27.0-28.0
         if length(find(amoc_sigma_10day_corr(year,1)==squeeze(stream_sigma_10day(:,year)))) > 2
            amoc_sigma_10day_corr(year,1)  = max(squeeze(stream_sigma_10day(131:580,year))); % 26.6-27.9
            AMOC_Rapid_sigma0_corr(year,1) = sigma_10day(find(amoc_sigma_10day_corr(year,1)==squeeze(stream_sigma_10day(:,year))),1);
         else
            AMOC_Rapid_sigma0_corr(year,1) = sigma_10day(find(amoc_sigma_10day_corr(year,1)==squeeze(stream_sigma_10day(:,year))),1);
         end
     end
     clear year

    % Time  
    tme_RAPID_10day   = ncread('meridional_transports.nc','time');    % days since 1950-01-01
    tme_RAPID_10day   = 1950 + tme_RAPID_10day./365.25;

    % Monthly AMOC averages from 10-day mean
    count = 1;
    for month = 1:3:length(amoc_depth_10day)-2
        amoc_depth_mon     (count,1)  = nanmean(amoc_depth_10day     ((count-1)*3+1:(count-1)*3+3,1),1);
        amoc_sigma_mon     (count,1)  = nanmean(amoc_sigma_10day     ((count-1)*3+1:(count-1)*3+3,1),1);
        amoc_sigma_mon_corr(count,1)  = nanmean(amoc_sigma_10day_corr((count-1)*3+1:(count-1)*3+3,1),1);
        count = count + 1;
    end
    clear month year count  
    tme_RAPID_mon = tme_RAPID_10day(2:3:end-2,1); % Time series from April 2004 to March 2024

    amoc_depth_mon       = runmean(amoc_depth_mon,30);
    amoc_sigma_mon       = runmean(amoc_sigma_mon,30);
    amoc_sigma_mon_corr  = runmean(amoc_sigma_mon_corr,30);
% #########################################################################
% #########################################################################



% #########################################################################
% #########################################################################
% Plotting 1 - AMOC in All Datasets and AMOC Decomposition
   figure('Color',[1 1 1]);  %create a new figure of white color background
   ixs = 0.046; ixe = 0.070;  ixd = 0.020; ixw = (1-ixs-ixe-3*ixd)/4;
   iys = 0.070; iye = 0.040;  iyd = 0.045; iyw = (1-iys-iye-2*iyd)/3;

   pos{11}  = [ixs+0*ixw+0*ixd  iys+2*iyw+2*iyd   ixw 1.0*iyw]; 
   pos{12}  = [ixs+1*ixw+1*ixd  iys+2*iyw+2*iyd   ixw 1.0*iyw]; 
   pos{13}  = [ixs+2*ixw+2*ixd  iys+2*iyw+2*iyd   ixw 1.0*iyw]; 
   pos{14}  = [ixs+3*ixw+3*ixd  iys+2*iyw+2*iyd   ixw 1.0*iyw]; 

   pos{21}  = [ixs+0*ixw+0*ixd  iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   pos{22}  = [ixs+1*ixw+1*ixd  iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   pos{23}  = [ixs+2*ixw+2*ixd  iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   pos{24}  = [ixs+3*ixw+3*ixd  iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   
   pos{31}  = [ixs+0*ixw+0*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
   pos{32}  = [ixs+1*ixw+1*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
   pos{33}  = [ixs+2*ixw+2*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
   pos{34}  = [ixs+3*ixw+3*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
     
% ######################################################################### 
    clear color color0 
    color0=cbrewer('div', 'RdBu', 40,'pchip');
    color0=color0(size(color0,1):-1:1,:);
% #########################################################################


% #########################################################################
% #########################################################################
% a-d: 1975-2000
% #########################################################################
subplot('position',pos{11})
      imagesc(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,2)./1e6,'AlphaData',~isnan(AMOCyg_ESM_005_8000(:,:,2)));
            
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,2)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,2)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,2)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,2)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_ESM_005_8000(:,:,2);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
          
      % ###################################################################
      dens_rag_01 = (21.1:0.1:28.9)';
      % Intermediate-Deep Water Cell: > 26.5
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(56)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(70)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(130)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      
      % Subpolar IW-DW Cell: North of 45N 
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(56)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(70)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(150)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      % ###################################################################

      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',[],'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',{'21','22','23','24','25','26','27','28'},'FontSize',18)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      ylabel('Neutral density [ kg m^{-3} ]','color','k','fontsize',18) % left y-axis
      title('a. AMOC stf., IAP, 1975-2000','fontsize',19,'FontWeight','bold')
% #########################################################################
   

% #########################################################################
subplot('position',pos{12})
      imagesc(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,5)./1e6,'AlphaData',~isnan(AMOCyg_ESM_005_8000(:,:,5)));
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,5)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,5)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,5)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,5)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
            
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_ESM_005_8000(:,:,5);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
     
    
      % ###################################################################
      % Intermediate-Deep Water Cell: > 26.5
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(56)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(70)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(130)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      
      % Subpolar IW-DW Cell: North of 45N 
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(56)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(70)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(150)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      % ###################################################################
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',[],'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',18)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      title('b. AMOC stf., EN4, 1975-2000','fontsize',19,'FontWeight','bold')
% #########################################################################



% #########################################################################
subplot('position',pos{13})
      imagesc(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_8000(:,:,4)./1e6,'AlphaData',~isnan(AMOCyg_ESM_005_8000(:,:,4)));
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),smooth2a(AMOCyg_ESM_005_8000(:,:,4),1,1)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',300,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),smooth2a(AMOCyg_ESM_005_8000(:,:,4),1,1)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),smooth2a(AMOCyg_ESM_005_8000(:,:,4),1,1)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),smooth2a(AMOCyg_ESM_005_8000(:,:,4),1,1)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_ESM_005_8000(:,:,4);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
    
      % ###################################################################
      % Intermediate-Deep Water Cell: > 26.5
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(56)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(70)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(130)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      
      % Subpolar IW-DW Cell: North of 45N 
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(56)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(70)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(150)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      % ###################################################################
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',[],'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',18)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      title('c. AMOC stf., ISH, 1975-2000','fontsize',19,'FontWeight','bold')
% #########################################################################


% #########################################################################
  hBar14 = colorbar('EastOutside');
  get(hBar14, 'Position') ;
  set(hBar14, 'Position', [ixs+3*ixw+2*ixd+0.010 iys+2.10*iyw+2*iyd 0.011 0.80*iyw]);
  set(hBar14,'ytick',-25:5:25,'yticklabel',{'<-25','<-20','-15','-10','-5','0','5','10','15','>20','>25'},'fontsize',18,'FontName','Arial','LineWidth',1.2,'TickLength',0.085);

  ylabel(hBar14, '[ Sv ]','rotation',90,'fontsize',18,'FontName','Arial');
% #########################################################################
% #########################################################################



% #########################################################################
% #########################################################################
% e-h: 2004-2025
% #########################################################################
subplot('position',pos{21})
      imagesc(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,2)./1e6,'AlphaData',~isnan(AMOCyg_ESM_005_0425(:,:,2)));
           
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,2)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,2)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,2)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,2)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])  
            
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_ESM_005_0425(:,:,2);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
    
      % ###################################################################
      % Intermediate-Deep Water Cell: > 26.5
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(56)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(70)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(130)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      
      % Subpolar IW-DW Cell: North of 45N 
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(56)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(70)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(150)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      % ###################################################################

      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_UP_345S_tri = plot(-34.5,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',[],'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',{'21','22','23','24','25','26','27','28'},'FontSize',18)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      ylabel('Neutral density [ kg m^{-3} ]','color','k','fontsize',18) % left y-axis
      title('d. AMOC stf., IAP, 2004-2025','fontsize',19,'FontWeight','bold')
% #########################################################################

    

% #########################################################################
subplot('position',pos{22})
      imagesc(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,5)./1e6,'AlphaData',~isnan(AMOCyg_ESM_005_0425(:,:,5)));
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,5)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,5)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,5)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,5)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_ESM_005_0425(:,:,5);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      

      % ###################################################################
      % Intermediate-Deep Water Cell: > 26.5
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(56)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(70)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(130)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      
      % Subpolar IW-DW Cell: North of 45N 
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(56)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(70)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(150)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      % ###################################################################
      
      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_UP_345S_tri = plot(-34.5,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',[],'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',18)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      title('e. AMOC stf., EN4, 2004-2025','fontsize',19,'FontWeight','bold')
% #########################################################################


% #########################################################################
subplot('position',pos{23})
      imagesc(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,4)./1e6,'AlphaData',~isnan(AMOCyg_ESM_005_0425(:,:,4)));
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),smooth2a(AMOCyg_ESM_005_0425(:,:,4),1,1)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',300,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),smooth2a(AMOCyg_ESM_005_0425(:,:,4),1,1)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),smooth2a(AMOCyg_ESM_005_0425(:,:,4),1,1)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),smooth2a(AMOCyg_ESM_005_0425(:,:,4),1,1)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_ESM_005_0425(:,:,4);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      

      % ###################################################################
      % Intermediate-Deep Water Cell: > 26.5
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(56)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(70)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(130)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      
      % Subpolar IW-DW Cell: North of 45N 
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(56)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(70)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(150)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      % ###################################################################
      
      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_UP_345S_tri = plot(-34.5,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',[],'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',18)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      title('f. AMOC stf., ISH, 2004-2025','fontsize',19,'FontWeight','bold')
% #########################################################################


% #########################################################################
subplot('position',pos{24})
      imagesc(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,3)./1e6,'AlphaData',~isnan(AMOCyg_ESM_005_0425(:,:,3)));
            
      % ###################################################################
      % Un-resolved density range below > 27.8
      hold on 
      line278=plot(lat_IAP,27.80*ones(length(lat_IAP)));
      set(line278,'linestyle','--','color',[.7 .7 .7],'linewidth',1.2);
      hold on 
      line278=plot(lat_IAP,27.90*ones(length(lat_IAP)));
      set(line278,'linestyle','--','color',[.7 .7 .7],'linewidth',1.2);
      hold on 
      line278=plot(lat_IAP,28.00*ones(length(lat_IAP)));
      set(line278,'linestyle','--','color',[.7 .7 .7],'linewidth',1.2);
      hold on 
      line278=plot(lat_IAP,28.10*ones(length(lat_IAP)));
      set(line278,'linestyle','--','color',[.7 .7 .7],'linewidth',1.2);
      hold on 
      line278=plot(lat_IAP,28.20*ones(length(lat_IAP)));
      set(line278,'linestyle','--','color',[.7 .7 .7],'linewidth',1.2);
      hold on 
      line278=plot(lat_IAP,28.30*ones(length(lat_IAP)));
      set(line278,'linestyle','--','color',[.7 .7 .7],'linewidth',1.2);
      hold on 
      line278=plot(lat_IAP,28.40*ones(length(lat_IAP)));
      set(line278,'linestyle','--','color',[.7 .7 .7],'linewidth',1.2);
      % ###################################################################
      
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,3)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,3)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),AMOCyg_ESM_005_0425(:,:,3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_ESM_005_0425(:,:,3);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
    
      % ###################################################################
      % Intermediate-Deep Water Cell: > 26.5
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(56)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(70)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(130)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0    , 0.447, 0.741],'linewidth',3.0);
      
      % Subpolar IW-DW Cell: North of 45N 
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(56)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131:150),dens_rag_01(70)*ones(length(lat_IAP(131:150))));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(131)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      hold on 
      line_SPDW = plot(lat_IAP(150)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_SPDW,'linestyle','-','color',[0.301, 0.745, 0.933],'linewidth',3.0);
      % ###################################################################
      
      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_UP_345S_tri = plot(-34.5,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',[],'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',18)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      title('g. AMOC stf., Argo, 2004-2025','fontsize',19,'FontWeight','bold')
      

      hBar24 = colorbar('EastOutside');
      get(hBar24, 'Position') ;
      set(hBar24, 'Position', [ixs+4*ixw+3*ixd+0.010 iys+1.10*iyw+1*iyd 0.011 0.80*iyw]);
      set(hBar24,'ytick',-25:5:25,'yticklabel',{'<-25','<-20','-15','-10','-5','0','5','10','15','>20','>25'},'fontsize',18,'FontName','Arial','LineWidth',1.2,'TickLength',0.09);
      
      ylabel(hBar24, '[ Sv ]','rotation',90);
% #########################################################################
% #########################################################################



% #########################################################################
% Deccomposition
% #########################################################################
% #########################################################################
subplot('position',pos{31})
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_0425(:,:,2:5),3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_F_ESM_005_0425(:,:,2:5),3))); 
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_0425(:,:,2:5),3)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_0425(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_0425(:,:,2:5),3)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_0425(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = nanmean(AMOCyg_F_ESM_005_0425(:,:,2:5),3);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_UP_345S_tri = plot(-34.5,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',{'60\circS','30\circS','0','30\circN','60\circN'},'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',{'21','22','23','24','25','26','27','28'},'FontSize',18)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      ylabel('Neutral density [ kg m^{-3} ]','color','k','fontsize',18) % left y-axis
      xlabel(' Latitude ','color','k','fontsize',18) 
      title('h. Air-sea fluxes','fontsize',19,'FontWeight','bold')

      
      hBar31 = colorbar('EastOutside');
      get(hBar31, 'Position') ;
      set(hBar31, 'Position', [ixs+0.75*ixw+0*ixd+0.010 iys+0.4*iyw+0*iyd 0.007 0.55*iyw]);
      set(hBar31,'ytick',-25:5:25,'yticklabel',{'<-25','<-20','-15','-10','-5','0','5','10','15','>20','>25'},'fontsize',18,'FontName','Arial','LineWidth',1.2,'TickLength',0.08);
% #########################################################################




% #########################################################################
subplot('position',pos{32})
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_N_ESM_005_0425(:,:,2:5),3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_N_ESM_005_0425(:,:,2:5),3)));
            
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_N_ESM_005_0425(:,:,2:5),3)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_N_ESM_005_0425(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_N_ESM_005_0425(:,:,2:5),3)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_N_ESM_005_0425(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
      
      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_UP_345S_tri = plot(-34.5,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',{'60\circS','30\circS','0','30\circN','60\circN'},'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',18)
      set(gca,'tickdir','in','box','on')
      xlabel(' Latitude ','color','k','fontsize',18) 
      grid off
      colormap(gca,color0)
      caxis([-8 8]);    
      title('i. Mesoscale mixing','fontsize',19,'FontWeight','bold')
% #########################################################################


% #########################################################################
subplot('position',pos{33})
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_V_ESM_005_0425(:,:,2:5),3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_V_ESM_005_0425(:,:,2:5),3)));
      
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_V_ESM_005_0425(:,:,2:5),3)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',300,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_V_ESM_005_0425(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_V_ESM_005_0425(:,:,2:5),3)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_V_ESM_005_0425(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################

      
      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_UP_345S_tri = plot(-34.5,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',{'60\circS','30\circS','0','30\circN','60\circN'},'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',18)
      set(gca,'tickdir','in','box','on')
      xlabel(' Latitude ','color','k','fontsize',18) 
      grid off
      colormap(gca,color0)
      caxis([-8 8]);  
      title('j. Vertical mixing','fontsize',19,'FontWeight','bold')
% #########################################################################


% #########################################################################
subplot('position',pos{34})
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_dM_ESM_005_0425(:,:,2:5),3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_dM_ESM_005_0425(:,:,2:5),3)));
      
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_dM_ESM_005_0425(:,:,2:5),3)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_dM_ESM_005_0425(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_dM_ESM_005_0425(:,:,2:5),3)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_dM_ESM_005_0425(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
      
      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_UP_345S_tri = plot(-34.5,28.35,'^','MarkerSize',15,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      
      
      xlim([-35 70])
      ylim([23.0 28.35])
      set(gca,'XTick',-60:30:60)
      set(gca,'XTickLabel',{'60\circS','30\circS','0','30\circN','60\circN'},'FontSize',18)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',18)
      set(gca,'tickdir','in','box','on')
      xlabel(' Latitude ','color','k','fontsize',18) 
      grid off
      colormap(gca,color0)
      caxis([-8 8]);  
      title('k. Volume tendency','fontsize',19,'FontWeight','bold')
      
      
      hBar34 = colorbar('EastOutside');
      get(hBar34, 'Position') ;
      set(hBar34, 'Position', [ixs+4*ixw+3*ixd+0.010 iys+0.10*iyw+0*iyd 0.011 0.80*iyw]);
      set(hBar34,'ytick',-8:2:8,'yticklabel',{'<-8','-6','-4','-2','0','2','4','6','>8'},'fontsize',18,'FontName','Arial','LineWidth',1.2,'TickLength',0.09);
      
      ylabel(hBar34, 'Panels (i-k). [ Sv ]','rotation',90);
% #########################################################################

cd('/Users/**/8_AMOC_Streamfunction')

% #########################################################################  
% #########################################################################

