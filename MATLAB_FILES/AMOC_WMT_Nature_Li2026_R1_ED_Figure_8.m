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
%% 3. AMOC Streamfuction at 26N by Air-Sea Fluxes, SWR Penetration, and Time Series 
clc; clear

% #########################################################################
% #########################################################################
% 1. With SWR Depth Effects Included
cd('/Users/**/8_AMOC_Streamfunction')
load AMOC_Streamfunction_from_WMT_SGroeskamp2019_70N_ATL_G005Bin_V41_ESM_12MON_ANNUAL.mat
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################
% 2. SWR Depth Effects Excluded
cd('/Users/**/8_AMOC_Streamfunction')
load AMOC_Streamfunction_from_WMT_SGroeskamp2019_70N_ATL_G005Bin_V41_ESM_12MON_ANNUAL_test_SWR_depth_excluded.mat
% #########################################################################
% #########################################################################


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
% tme_RAPID_mon = (2004+3/12: 1/12: 2024+3/12)'; % Time series from April 2004 to March 2024
tme_RAPID_mon = tme_RAPID_10day(2:3:end-2,1); % Time series from April 2004 to March 2024

amoc_depth_mon       = runmean(amoc_depth_mon,30);
amoc_sigma_mon       = runmean(amoc_sigma_mon,30);
amoc_sigma_mon_corr  = runmean(amoc_sigma_mon_corr,30);
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################
% Plot 3: Comparing air-sea fluxes without SWR penetration
   figure('Color',[1 1 1]);  %create a new figure of white color background
   ixs = 0.045; ixe = 0.02;  ixd = 0.045; ixw = (1-ixs-ixe-2*ixd)/3;
   iys = 0.200; iye = 0.15;  iyd = 0.120; iyw = (1-iys-iye-0*iyd)/1;
   pos{11}  = [ixs+0*ixw+0.0*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
   pos{21}  = [ixs+1*ixw+0.6*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
   pos{31}  = [ixs+2*ixw+2.0*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
% ######################################################################### 
    clear color color0 
    color0=cbrewer('div', 'RdBu', 40,'pchip');
    color0=color0(size(color0,1):-1:1,:);
% #########################################################################


% #########################################################################
% #########################################################################
% Masking out un-real density 
% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction_Z_convt/')
load(['cal_AMOC_Z_Streamfunction_V4_ESM_Observations_Z_Convt_2_IAPv42_Annual_Gam_19402023.mat'],...
      'gamma_lat_minmax_ann','dep_IAP','lon_IAP','lat_IAP','time_ann')
% #########################################################################
% #########################################################################
% Removing the density layer that does not exit
AMOCyg_F_ESM_005        (AMOCyg_F_ESM_005      ==0) = NaN;
AMOCyg_F_ESM_005_noSWR  (AMOCyg_F_ESM_005_noSWR==0) = NaN;
for esm = 1:size(AMOCyg_F_ESM_005,3)
    for lat_num = 1:size(AMOCyg_F_ESM_005,2)
        % #########################################
        AMOCyg_lat   = squeeze(AMOCyg_F_ESM_005(:,lat_num,esm));
        % min density at each latitude
        AMOCyg_lat(dens_rag_005 < min(squeeze(gamma_lat_minmax_ann(lat_num,1,65:84))))=NaN;
        % max density at each latitude
        AMOCyg_lat(dens_rag_005 > max(squeeze(gamma_lat_minmax_ann(lat_num,2,65:84))))=NaN;
        AMOCyg_F_ESM_005(:,lat_num,esm) = AMOCyg_lat; 
        clear AMOCyg_lat
        % #########################################
        AMOCyg_lat   = squeeze(AMOCyg_F_ESM_005_noSWR(:,lat_num,esm));
        % min density at each latitude
        AMOCyg_lat(dens_rag_005 < min(squeeze(gamma_lat_minmax_ann(lat_num,1,65:84))))=NaN;
        % max density at each latitude
        AMOCyg_lat(dens_rag_005 > max(squeeze(gamma_lat_minmax_ann(lat_num,2,65:84))))=NaN;
        AMOCyg_F_ESM_005_noSWR(:,lat_num,esm) = AMOCyg_lat; 
        clear AMOCyg_lat
        % #########################################
    end
end
% #########################################################################
% #########################################################################

  
% #########################################################################
subplot('position',pos{11})
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005,3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_F_ESM_005,3)));


      % ###################################################################
      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',18,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
      text(26+1,28.26, 'RAPID (26\circN)','fontsize',16,'FontWeight','normal'); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',18,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      text(53+1,28.26, 'OSNAP','fontsize',16,'FontWeight','normal'); 
      % ################################################################### 
      % ################################################################### 
      
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005,3)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005,3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   

      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005,3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])  
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_F_ESM_005(:,:,1:5);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = 10;
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   
      
      % IW-DW Cell
      AMOCyg_ESM_005_IWDW              = AMOCyg_F_ESM_005(:,:,1:5);
      AMOCyg_ESM_005_IWDW(1:111,:,:)   = NaN;
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_IWDW,3)./1e6,10:5:20,'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',3.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])  
      % ###################################################################
      

      % ###################################################################
      % Intermediate-Deep Water Cell
      hold on 
      dens_rag_01 = (21.1 :0.1: 28.9)';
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
      
      % Subpolar Cell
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
      
      
      xlim([-25 66])
      ylim([21.5 28.35])
      set(gca,'XTick',-60:20:80)
      set(gca,'XTickLabel',{'60\circS','40\circS','20\circS','0','20\circN','40\circN','60\circN'},'FontSize',22)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',{'21','22','23','24','25','26','27','28'},'FontSize',22)

      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-20 20]);  
      ylabel('Neutral density [ kg m^{-3} ]','color','k','fontsize',22) % left y-axis
      xlabel(' Latitude ','color','k','fontsize',22) 
      title('a. AMOC by air-sea flux','fontsize',24,'FontWeight','bold')


      hBar11 = colorbar('horiz');
      get(hBar11, 'Position') ;
      set(hBar11, 'Position', [ixs+0.5*ixw+0*ixd iys+0*iyw-0.9*iyd 1*ixw+0.4*ixd 0.018]);
      set(hBar11,'ytick',-25:5:25,'yticklabel',{'<-25','<-20','-15','-10','-5','0','5','10','15','>20','>25'},'fontsize',22,'FontName','Arial','LineWidth',1.2,'TickLength',0.030);
      
      ylabel(hBar11, '[ Sv ]','rotation',0,'fontsize',22);
% #########################################################################
   

% #########################################################################
   subplot('position',pos{21})
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_noSWR,3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_F_ESM_005_noSWR,3)));
       
      % ###################################################################
      % ################################################################### 
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_UP_26N_tri  = plot(26,28.35,'^','MarkerSize',18,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
      text(26+1,28.26, 'RAPID (26\circN)','fontsize',16,'FontWeight','normal'); 
    
      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_UP_53N_tri  = plot(53,28.35,'^','MarkerSize',18,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      text(53+1,28.26, 'OSNAP','fontsize',16,'FontWeight','normal'); 
      % ################################################################### 
      % ################################################################### 
      
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_noSWR,3)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_noSWR,3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_noSWR,3)./1e6,[10 10],'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',3.0);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_F_ESM_005_noSWR,3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_F_ESM_005_noSWR(:,:,1:5);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[15 15],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02       = 15;
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2]) 
      
      % IW-DW Cell
      AMOCyg_ESM_005_IWDW              = AMOCyg_F_ESM_005_noSWR(:,:,1:5);
      AMOCyg_ESM_005_IWDW(1:111,:,:) = NaN;
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_IWDW,3)./1e6,[15 15],'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',3.5);
      v02=-25:5:25;
      clabel(C02,h02,v02,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
      
      % ###################################################################
      % Intermediate-Deep Water Cell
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
      
      
      % Subpolar Cell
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
      
      
      xlim([-25 66])
      ylim([21.5 28.35])
      set(gca,'XTick',-60:20:80)
      set(gca,'XTickLabel',{'60\circS','40\circS','20\circS','0','20\circN','40\circN','60\circN'},'FontSize',22)
      set(gca,'YTick',21:1:28.5)

      set(gca,'YTickLabel',[],'FontSize',22)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-20 20]);  
      xlabel(' Latitude ','color','k','fontsize',22) 
      title('b. SWR depth penetration excluded','fontsize',24,'FontWeight','bold')
% #########################################################################
% #########################################################################

      
% #########################################################################
% #########################################################################
subplot('position',pos{31})
    % #####################################################################
    % #####################################################################
    % Hydrographic Sections at 25N, Atkinson at al. (2012)
    % Intermediate 0-1100 m integration
    bar_25N_1957=errorbar((1957+ 9/12)',18.0, 2.9);
    set(bar_25N_1957,'color',[1.0 0.50 0.8], 'LineWidth', 3.0,'linestyle','-'); % [1.0 0.50 0.8]
    hold on
    bar_25N_1981=errorbar((1981+ 7/12)',17.6, 2.9);
    set(bar_25N_1981,'color',[1.0 0.50 0.8], 'LineWidth', 3.0);
    hold on
    bar_25N_1992=errorbar((1992+ 6/12)',18.6, 2.9);
    set(bar_25N_1992,'color',[1.0 0.50 0.8], 'LineWidth', 3.0);
    hold on
    bar_25N_1998=errorbar((1998+ 1/12)',16.8, 2.9);
    set(bar_25N_1998,'color',[1.0 0.50 0.8], 'LineWidth', 3.0);
    hold on
    bar_25N_2004=errorbar((2004+ 3/12)',16.1, 2.9);
    set(bar_25N_2004,'color',[1.0 0.50 0.8], 'LineWidth', 3.0);

    hold on
    line_25N_1957=plot((1957+ 9/12)',18.0,'s','MarkerSize',22,'MarkerFaceColor', [1.0 0.50 0.8], 'MarkerEdgeColor', [0.4 0.4 0.4]); % [1.0 0.75 0.8]
    set(line_25N_1957,'color',[1.0 0.50 0.8], 'LineWidth', 2.0);
    hold on   
    line_25N_1981=plot((1981+ 7/12)',17.6,'s','MarkerSize',22,'MarkerFaceColor', [1.0 0.50 0.8], 'MarkerEdgeColor', [0.4 0.4 0.4]);
    set(line_25N_1981,'color',[1.0 0.50 0.8], 'LineWidth', 2.0);
    hold on
    line_25N_1992=plot((1992+ 6/12)',18.6,'s','MarkerSize',22,'MarkerFaceColor', [1.0 0.50 0.8], 'MarkerEdgeColor', [0.4 0.4 0.4]);
    set(line_25N_1992,'color',[1.0 0.50 0.8], 'LineWidth', 2.0);
    hold on
    line_25N_1998=plot((1998+ 1/12)',16.8,'s','MarkerSize',22,'MarkerFaceColor', [1.0 0.50 0.8], 'MarkerEdgeColor', [0.4 0.4 0.4]);
    set(line_25N_1998,'color',[1.0 0.50 0.8], 'LineWidth', 2.0);
    hold on
    line_25N_2004=plot((2004+ 3/12)',16.1,'s','MarkerSize',22,'MarkerFaceColor', [1.0 0.50 0.8], 'MarkerEdgeColor', [0.4 0.4 0.4]);
    set(line_25N_2004,'color',[1.0 0.50 0.8], 'LineWidth', 2.0);
    % #####################################################################  
    % #####################################################################  

    
    % #####################################################################
    % #####################################################################
    % Satellite Altimetary AMOC from Frajka-Williams 2015 ['http://dx.doi.org/10.1002/2015GL063220']
    cd('/Users/**/9_AMOC_26N_Frajka-Williams_2015GR/')
    load('9_AMOC_Frajka-Williams_2015GRL.mat','recon');
    tme_AMOC_FW2015           = recon.time';
    dates                     = datetime(tme_AMOC_FW2015, 'ConvertFrom', 'datenum');
    tme_AMOC_FW2015           = (1993 :1/12: 2015-1/12)';
    AMOC_FW2015               = recon.mocproxy';
    
    AMOC_FW2015_temp          = smoothdata(AMOC_FW2015(10:246,1),'movmean',60); % 5-Year Running Mean
    AMOC_FW2015(10:246,1)     = AMOC_FW2015_temp; clear AMOC_FW2015_temp
    
    hold on
    line_FW2015               = plot(tme_AMOC_FW2015,AMOC_FW2015);
    set(line_FW2015,'color',    [0.694, 0.384, 0.556],'LineWidth',  3.0,'linestyle',':');
    hold on
    AMOC_FW2015(     1: 30,1) = NaN;
    AMOC_FW2015(end-29:end,1) = NaN;
    line_FW2015               = plot(tme_AMOC_FW2015,AMOC_FW2015);
    set(line_FW2015,'color',    [0.694, 0.384, 0.556],'LineWidth',  6.0,'linestyle','-');
    clear recon dates AMOC_FW2015 tme_AMOC_FW2015
    % #####################################################################
    % #####################################################################
    


    % #####################################################################
    % #####################################################################
    % RAPID AMOC (CORRECTED USING IW LAYER DENSITY)
    % Monthly AMOC averages from 10-day mean
    count = 1;
    for month = 1:3:length(amoc_sigma_10day)-2
        amoc_sigma_mon_corr(count,1) = nanmean(amoc_sigma_10day_corr((count-1)*3+1:(count-1)*3+3,1),1);
        count = count + 1;
    end
    clear month year count  

    % #####################################################################
    % 60-Month Running Mean
    amoc_sigma_mon_60Mon    = smoothdata(amoc_sigma_mon_corr,'movmean',60);
    hold on
    line_RAPID_edge         = plot(tme_RAPID_10day(2:3:end-2,1),amoc_sigma_mon_60Mon);
    set(line_RAPID_edge,'color',[0.3, 0.3, 0.3],'LineWidth',  2.5,'linestyle',':'); 
    amoc_sigma_mon_60Mon(     1: 30,1) = NaN;
    amoc_sigma_mon_60Mon(end-29:end,1) = NaN;
    hold on
    line_RAPID              = plot(tme_RAPID_10day(2:3:end-2,1),amoc_sigma_mon_60Mon);
    set(line_RAPID,    'color',[0.1, 0.1, 0.1],'LineWidth',  6.0,'linestyle','-'); 
    % #####################################################################
    % #####################################################################
    

    % #####################################################################
    % #####################################################################
    % OSNAP AMOC over 2014-2022
    % 12-Month Running Mean
    cd('/Users/**/9_AMOC_53N_OSNAP/')
    MOC_OSNAP_Mon          = ncread('OSNAP_MOC_MHT_MFT_TimeSeries_201408_202207_2025.nc','MOC_ALL');
    tme_OSNAP              = (2014+7/12:1/12:2022+6/12)';
    MOC_OSNAP_Mon          = smoothdata(MOC_OSNAP_Mon(:,1),'movmean',12); % 12-Month Running Mean
    MOC_OSNAP_Mon(1:6,1)=NaN;
    MOC_OSNAP_Mon(end-6:end,1)=NaN;
    hold on
    line_OSNAP             = plot(tme_OSNAP,MOC_OSNAP_Mon);
    set(line_OSNAP,'color',[0.9, 0.8, 0.2],'LineWidth',  1.5,'linestyle','-');
    clear tme_OSNAP MOC_OSNAP_Mon
    
    % 60-Month Running Mean
    cd('/Users/**/9_AMOC_53N_OSNAP/')
    MOC_OSNAP_Mon          = ncread('OSNAP_MOC_MHT_MFT_TimeSeries_201408_202207_2025.nc','MOC_ALL');
    tme_OSNAP              = (2014+7/12:1/12:2022+6/12)';
    MOC_OSNAP_Mon          = smoothdata(MOC_OSNAP_Mon(:,1),'movmean',60); % 5-Year Running Mean
    MOC_OSNAP_Mon(1:30,1)=NaN;
    MOC_OSNAP_Mon(end-30:end,1)=NaN;
    hold on
    line_OSNAP             = plot(tme_OSNAP,MOC_OSNAP_Mon);
    set(line_OSNAP,'color',[0.9, 0.8, 0.2],'LineWidth',  5.5,'linestyle','-');
    clear tme_OSNAP MOC_OSNAP_Mon
    % #####################################################################
    % #####################################################################  
    
    
    % #####################################################################
    % #####################################################################
    % Ensemble mean of IAPv4, IAPv4.2, EN4-ESM, SIO Argo (2004-), ISHII (1980-)
    % AMOC 26N Max, 15-Year Running Mean
    hold on 
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_withSWR(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',5.5,'linestyle','-');
    clear AMOC_time0

    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_F_withSWR(:,1:5),2),'movmean', 15)';     % Max Streamfunction
    line_ESM_15yr_F       = plot(time_ann_IAP,AMOC_time0);    
    set(line_ESM_15yr_F,'color',[0    , 0.447, 0.741],'LineWidth',4.0,'linestyle','-');
    clear AMOC_time0
     
    % AMOC 26N Max, 15-Year Running Mean, without SWR penetration
    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_noSWR(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N_noSWR    = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_noSWR,'color',[0.850, 0.325, 0.098],'LineWidth',7.5,'linestyle',':');
    clear AMOC_time0
    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_noSWR(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N_noSWR    = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_noSWR,'color',[0.850, 0.325, 0.098],'LineWidth',1.5,'linestyle','-');
    clear AMOC_time0

    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_F_noSWR(:,1:5),2),'movmean', 15)';     % Max Streamfunction
    line_ESM_15yr_F_noSWR = plot(time_ann_IAP,AMOC_time0);    
    set(line_ESM_15yr_F_noSWR,'color',[0    , 0.447, 0.741],'LineWidth',4.5,'linestyle',':');
    clear AMOC_time0
    % #####################################################################
    % #####################################################################
    
    
    % #####################################################################
    % #####################################################################
    % Hydrographic Sections at 25N, Kanzow at al. (2010)
    % Maximum streamfunction
    hold on
    line_25Nmax_1957=plot((1957+ 9/12)',20.1,'^','MarkerSize',22,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1957,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on   
    line_25Nmax_1981=plot((1981+ 7/12)',17.3,'^','MarkerSize',22,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1981,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_1992=plot((1992+ 6/12)',18.6,'^','MarkerSize',22,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1992,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_1998=plot((1998+ 1/12)',18.1,'^','MarkerSize',22,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1998,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_2004=plot((2004+ 3/12)',17.5,'^','MarkerSize',22,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_2004,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    % #####################################################################  
    % #####################################################################

    
    % #####################################################################    
    leg=legend([line_ESM_26N line_ESM_26N_noSWR line_ESM_15yr_F line_ESM_15yr_F_noSWR line_RAPID line_OSNAP line_FW2015 line_25N_1957 line_25Nmax_1957],...
                  'AMOC at 26\circN',...
                  'AMOC at 26\circN        (SWR penetration excluded)',...
                  'Air-sea flux at 26\circN',...
                  'Air-sea flux at 26\circN (SWR penetration excluded)',...
                  'RAPID 26\circN array',...
                  'OSNAP subpolar array',...
                  'Satellite altimetry',...
                  'Hydrographic sections at 25\circN',...
                  'Max. streamfunction at 25\circN',...
                  'Location','northeast','fontsize',14,'Orientation','vertical','NumColumns',1);
    set(leg,'fontsize',14)
    hold on
    legend('boxoff')
    % #####################################################################

    xlim([1974.5 2025.1])
    ylim([10.5 24.5]);
    set(gca,'XTick',1975:10:2025)
    set(gca,'XTickLabel',{'1975','1985','1995','2005','2015','2025'},'fontsize',22)
    set(gca,'YTick',11:2:26)
    set(gca,'YTickLabel',{'11','13','15','17','19','21','23','25'},'fontsize',22)
    grid off
    set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
    ylabel('[ Sv ]','color','k','fontsize',22) % left y-axis
    xlabel(' Year ','color','k','fontsize',22) 
    title('c. AMOC at 26\circN by air-sea flux','color','k','fontsize',24)
       
% #########################################################################
% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction_4_Test_SWR_Depth/')
% #########################################################################
% #########################################################################

