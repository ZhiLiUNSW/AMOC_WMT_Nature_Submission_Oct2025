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
%% FIGURE 2: AMOC STRENGTH AND VARIABILITY, R1, NATURE ####################
% #########################################################################
clc; clear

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
% PLOTTING - AMOC STRENGTH AND VARIABIITY AT 26N
clc
% #########################################################################
% #########################################################################
   figure('Color',[1 1 1]);  %create a new figure of white color background
   ixs = 0.047; ixe = 0.03;  ixd = 0.14; ixw = (1-ixs-ixe-1*ixd)/2;
   iys = 0.110; iye = 0.11;  iyd = 0.12; iyw = (1-iys-iye-1*iyd)/2;

   pos{31}  = [ixs+0*ixw+0.0*ixd   iys+0*iyw+0*iyd   ixw             2.0*iyw+1*iyd]; 
   pos{41}  = [ixs+1*ixw+0.4*ixd   iys+0*iyw+0*iyd   ixw+0.70*ixd    2.0*iyw+1*iyd]; 
% ######################################################################### 
    clear color color0 
    color0=cbrewer('div', 'RdBu', 40,'pchip');
    color0=color0(size(color0,1):-1:1,:);
% #########################################################################



% #########################################################################
% #########################################################################
% Masking out un-real density 
% #########################################################################
% #########################################################################
% ATL BASIN DENSITY [min max] FROM IAPv4.2
% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction_0_Depth_Space/')
load(['cal_AMOC_Z_Streamfunction_V4_ESM_Observations_Z_Convt_2_IAPv42_Annual_Gam_19402023.mat'],...
      'gamma_lat_minmax_ann','dep_IAP','lon_IAP','lat_IAP','time_ann')
% #########################################################################
% #########################################################################
% Removing the density layer that does not exit
AMOCyg_ESM_005  (AMOCyg_ESM_005==0) = NaN;
for esm = 1:size(AMOCyg_ESM_005,3)
    for lat_num = 1:size(AMOCyg_ESM_005,2)
        AMOCyg_lat   = squeeze(AMOCyg_ESM_005(:,lat_num,esm));
        % min density at each latitude
        AMOCyg_lat(dens_rag_005 < min(squeeze(gamma_lat_minmax_ann(lat_num,1,65:84))))=NaN;
        % max density at each latitude
        AMOCyg_lat(dens_rag_005 > max(squeeze(gamma_lat_minmax_ann(lat_num,2,65:84))))=NaN;
        AMOCyg_ESM_005(:,lat_num,esm) = AMOCyg_lat; 
        clear AMOCyg_lat
    end
end
% #########################################################################
% #########################################################################

pos{311}  = [ixs          iys+1.0*iyw+1.0*iyd   ixw 1.0*iyw+0.0*iyd]; 
pos{312}  = [ixs          iys+0.0*iyw+0.0*iyd   ixw 1.0*iyw+1.0*iyd]; 
subplot('position',pos{311})
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,1:5),3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_ESM_005(:,:,1:5),3)));

      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,1:5),3)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,1:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_ESM_005(:,:,1:5);
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.0);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   

      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,1:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
      % ###################################################################
      % Add an arrow annotation [x_start x_end] and [y_start y_end]
      % Equatorial Cell
      annotation('arrow', [ixs+0.32*ixw ixs+0.25*ixw], [iys+1.76*iyw+iyd iys+1.76*iyw+iyd],'Color', [0    , 0.447, 0.741], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20);
      annotation('arrow', [ixs+0.25*ixw ixs+0.32*ixw], [iys+1.49*iyw+iyd iys+1.49*iyw+iyd],'Color', [0    , 0.447, 0.741], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20);
      % Subtropical Cell
      annotation('arrow', [ixs+0.14*ixw ixs+0.22*ixw], [iys+1.25*iyw+iyd iys+1.25*iyw+iyd],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',15);
      annotation('arrow', [ixs+0.50*ixw ixs+0.57*ixw], [iys+1.34*iyw+iyd iys+1.34*iyw+iyd],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',15);
      % Transformation from surafce water to subtropical water
      annotation('arrow', [ixs+0.58*ixw ixs+0.70*ixw], [iys+1.32*iyw+iyd iys+1.01*iyw+iyd],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20);
      % ###################################################################  
      
      % ###################################################################
      % Add text on Subtropical and Subpolar Cells, and IW
      text(-11.0,23.10, 'Eq. Cell','fontsize',17,'FontWeight','normal');
      text( 11.0,24.25, 'Subtropical Cell','fontsize',17,'FontWeight','normal');
      % ###################################################################
       
      xlim([-34.5 70])
      ylim([21.5 26.0])
      set(gca,'XTick',-60:20:80)
      set(gca,'XTickLabel',[],'FontSize',22)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',{'21','22','23','24','25','26','27','28'},'FontSize',22)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      ylabel('Neutral density [ kg m^{-3} ]     ','color','k','fontsize',22) % left y-axis
      title('a. AMOC streamfunction','fontsize',24,'FontWeight','bold')
      
      % ################################################################### 
      % Only show top, left, and right boundaries
      set(gca,'box','off')              % remove full box
      set(gca,'YAxisLocation','left')   % keep left y-axis ticks
      set(gca,'XAxisLocation','top')
      % To re-draw only vertical axis lines:
      ax = gca;
      ax.XColor = 'k';  % show x-axis ticks and labels
      ax.YColor = 'k';  % show y-axis ticks and labels
      
      yl = ylim;              % current y-axis limits
      xl = xlim;              % current x-axis limits
      hold on
      line_bond_r1 = plot([xl(2) xl(2)], yl, 'k','linewidth',1.5);   % vertical line at right edge
      % ################################################################### 
% #########################################################################

   

% #########################################################################    
subplot('position',pos{312})
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,:),3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_ESM_005,3)));

      % ###################################################################
      % ################################################################### 
      % Mark the mooring arrays
      dens_rag_01 = (21.1 :0.1: 28.9)';
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_IW_26N      = plot(26*ones(length(dens_rag_005(111:146))),dens_rag_005(111:146));
      set(line_IW_26N,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      hold on
      line_UP_26N_cir  = plot(26, dens_rag_005(111), '.','MarkerSize',18,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.9, 0.1, 0.1]);
      set(line_UP_26N_cir,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
      hold on
      line_UP_26N_tri  = plot(26, 28.35,             '^','MarkerSize',20,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
      text(26+1,28.26, 'RAPID (26\circN)','fontsize',16,'FontWeight','normal'); 

      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_IW_53N      = plot(53*ones(length(dens_rag_005(111:146))),dens_rag_005(111:146));
      set(line_IW_53N,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      hold on 
      line_UP_53N_cir  = plot(53, dens_rag_005(111),'.','MarkerSize',18,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.301, 0.745, 0.933]);
      set(line_UP_53N_cir,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      hold on 
      line_UP_53N_tri  = plot(53, 28.35,            '^','MarkerSize',20,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      text(53+1,28.26, 'OSNAP','fontsize',16,'FontWeight','normal'); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_IW_345S      = plot(-34.5*ones(length(dens_rag_005(111:146))),dens_rag_005(111:146));
      set(line_IW_345S,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      hold on 
      line_UP_345S_cir  = plot(-34.5,dens_rag_005(111),'.','MarkerSize',18,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.7, 0.2]);
      set(line_UP_345S_cir,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      hold on 
      line_UP_345S_tri  = plot(-34.5,28.35,            '^','MarkerSize',20,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      text(-34.5+1,28.26, 'SAMBA (34.5\circS)','fontsize',16,'FontWeight','normal'); 
      % ################################################################### 
      % ################################################################### 
      
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005,3)./1e6,-20:10:-10,'k-');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005,3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C022,h022]=contour(lat_IAP,dens_rag_005(1:111),nanmean(AMOCyg_ESM_005(1:111,:,:),3)./1e6,[10 10],'k-');
      set(h022,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v022=-25:5:25;
      clabel(C022,h022,v022,'labelspacing',200,'fontsize',16,'color',[.2 .2 .2])
      % IW-DW Cell
      hold on 
      [C021,h021]=contour(lat_IAP,dens_rag_005(112:end),nanmean(AMOCyg_ESM_005(112:end,:,:),3)./1e6,[10 10],'k-');
      set(h021,'color',[.8 .1 .1],'linewidth',4.0);
      v021=-25:5:25;
      clabel(C021,h021,v021,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005,3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      

      % ###################################################################
      dens_rag_01 = (21.1 :0.1: 28.9)';
      % Subtropical Cell
      % Intermediate Cell
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(56)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0.2  , 0.6  , 0.6],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101:130),dens_rag_01(70)*ones(length(lat_IAP(101:130))));
      set(line_STIW,'linestyle','-','color',[0.2  , 0.6  , 0.6],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(101)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0.2  , 0.6  , 0.6],'linewidth',3.0);
      hold on 
      line_STIW = plot(lat_IAP(130)*ones(length(dens_rag_01(56:70))),dens_rag_01(56:70));
      set(line_STIW,'linestyle','-','color',[0.2  , 0.6  , 0.6],'linewidth',3.0);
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
      
      
      % ###################################################################
      % Add an arrow annotation [x_start x_end] and [y_start y_end]
      % Subtropical Cell
      annotation('arrow', [ixs+0.680*ixw ixs+0.600*ixw], [iys+0.73*iyw+iyd iys+0.73*iyw+iyd],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20,'linestyle','-');
      % Subpolar Cell from AAIW to NADW
      annotation('arrow', [ixs+0.080*ixw ixs+0.200*ixw], [iys+0.88*iyw iys+0.88*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 6,'HeadWidth', 20, 'HeadLength',20);
      annotation('arrow', [ixs+0.440*ixw ixs+0.560*ixw], [iys+0.88*iyw iys+0.88*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 6,'HeadWidth', 20, 'HeadLength',20);
      % Transformation from intermediate water to LSW
      annotation('arrow', [ixs+0.780*ixw ixs+0.880*ixw], [iys+0.84*iyw iys+0.62*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20);
      annotation('arrow', [ixs+0.895*ixw ixs+0.863*ixw], [iys+0.57*iyw iys+0.38*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 13, 'HeadLength',15);
      annotation('arrow', [ixs+0.200*ixw ixs+0.080*ixw], [iys+0.34*iyw iys+0.34*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 6,'HeadWidth', 20, 'HeadLength',20);
      annotation('arrow', [ixs+0.560*ixw ixs+0.440*ixw], [iys+0.34*iyw iys+0.34*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 6,'HeadWidth', 20, 'HeadLength',20);
      % ###################################################################  
      
 
      % ###################################################################
      % Add text on Subtropical and Subpolar Cells, and IW
      text( 27.0,26.15, 'STMW','fontsize',17,'FontWeight','normal');
      text(-34.0,27.13, 'Antarctic Intermediate Water','fontsize',19,'FontWeight','normal')
      text( 32.0,27.80, 'LSW and NADW','fontsize',19,'FontWeight','normal'); 
      % ###################################################################
      
      xlim([-34.5 70])
      ylim([26.0 28.35])
      set(gca,'XTick',-60:20:80)
      set(gca,'XTickLabel',{'60\circS','40\circS','20\circS','0','20\circN','40\circN','60\circN'},'FontSize',22)
      set(gca,'YTick',26:0.5:28.5)
      set(gca,'YTickLabel',{[],'26.5','27','27.5','28','28.5'},'FontSize',22)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-20 20]);  
      xlabel(' Latitude ','color','k','fontsize',22) 

      % ################################################################### 
      % Only show bottom, left, and right boundaries
      set(gca,'box','off')              % remove full box
      set(gca,'XAxisLocation','bottom') % keep bottom x-axis ticks
      set(gca,'YAxisLocation','left')   % keep left y-axis ticks

      % To re-draw only vertical axis lines:
      ax = gca;
      ax.XColor = 'k';  % show x-axis ticks and labels
      ax.YColor = 'k';  % show y-axis ticks and labels
      
      yl = ylim;              % current y-axis limits
      xl = xlim;              % current x-axis limits
      hold on
      line_bond_r2 = plot([xl(2) xl(2)], yl, 'k','linewidth',1.5);   % vertical line at right edge
      % ################################################################### 
      
% #########################################################################   
  hBar21 = colorbar('EastOutside');
  get(hBar21, 'Position') ;
  set(hBar21, 'Position', [ixs+0.83*ixw+0*ixd iys+1.2*iyw+0*iyd 0.009 0.7*iyw+0*iyd]);
  set(hBar21,'ytick',-25:5:25,'yticklabel',{'<-25','<-20','-15','-10','-5','0','5','10','15','>20','>25'},'fontsize',19,'FontName','Arial','LineWidth',1.2,'TickLength',0.06);
  ylabel(hBar21, '[ Sv ]','rotation',90,'fontsize',19);
% #########################################################################  
% #########################################################################



% #########################################################################
% #########################################################################
% Inset map in bottom right corner of bottom panel
% #########################################################################
% V4: map of ATL mask
% Define inset position
inset_pos = [ixs+0.68*ixw iys+1.60*iyw+iyd 0.315*ixw 0.38*iyw];  % [left bottom width height]
axes('Position', inset_pos);

    % #####################################################################
    % AMOC AND ATLANTIC BASIN MASKC:
      disp('Basin Mask#')
      load('heat_content_anomaly_0-2000_pentad_Levitus2012.mat',...
            'lon_Lev','lat_Lev','basin_mask')
      basin_mask_AO=basin_mask; clear basin_mask
      basin_mask_AO(basin_mask_AO>1)=NaN;
      basin_mask_AO(basin_mask_AO<1)=NaN;

      % Remapping AMOC Mask onto IAP Grids [-179 180]
      [lo,la] = meshgrid((lon_IAP)',(lat_IAP)');
      basin_mask_AO(:,:)=griddata(lon_Lev,lat_Lev,squeeze(basin_mask_AO(:,:))',lo',la','nearest');
      clear lon_Lev lat_Lev lo la
      basin_mask_AO(1:80,   :)=NaN; % 100W
      basin_mask_AO(210:end,:)=NaN; %  30E
      % Set 70N as the Northern Boundary
      basin_mask_AO(:,    162:end)=NaN;
      basin_mask_AO(80:95,155:162)=NaN;
      % Set 35S as the Southern Boundary
      basin_mask_AO(:,      1: 55)=NaN;
    % #####################################################################

    % #####################################################################
    % Plot the Atlantic basin mask map
        m_proj('robinson','lon',[-180 180],'lat',[-80 80]);  
        m_pcolor(lon_IAP,lat_IAP,basin_mask_AO');
        shading flat
        hold on

        % Customize the map grid and coastlines
        m_grid('box','on','tickdir','in','linestyle','none','LineWidth',1.5,...
               'ticklen',0.01,'fontsize',12,...
               'xticklabels',[],'yticklabels',[]);  % Hide axis labels for compactness
        m_coast('patch',[0.6 0.6 0.6],'edgecolor',[0.4 0.4 0.4]); 
        hold on

        % Apply colormap
        clear color color0 
        color = cbrewer('seq', 'Oranges',3,'pchip');
        colormap(gca, color)
        caxis([0 1]);
        % #################################################################

        % #################################################################
        % Indicate positions of morring arrays
        % RAPID at 26N/26.5N
        hold on 
        m_plot((lon_IAP(98,1):1:lon_IAP(164,1))',26.*ones(length((lon_IAP(98,1):1:lon_IAP(164,1))'),1),'color',[0.6, 0.1, 0.1],'linewidth',4.0,'linestyle',':');

        % SAMBA at 34.5S
        hold on 
        m_plot((lon_IAP(124,1):1:lon_IAP(206,1))',-34.5.*ones(length((lon_IAP(124,1):1:lon_IAP(206,1))'),1),'color',[0.2, 0.7, 0.2],'linewidth',4.0,'linestyle',':');

        % OSNAP Arrays between 50N and 60N
        cd('/Users/**/9_AMOC_53N_OSNAP/')
        loc_osnap_lon = ncread('OSNAP_moorings_position.nc','lon_sect');
        loc_osnap_lat = ncread('OSNAP_moorings_position.nc','lat_sect');
        for i = 1:length(loc_osnap_lon)-1
            hold on 
            m_plot([loc_osnap_lon(i) loc_osnap_lon(i+1)],[loc_osnap_lat(i) loc_osnap_lat(i+1)], 'color',[0.301, 0.745, 0.933], 'linewidth',4.0, 'linestyle','-');
        end
        clear i loc_osnap_lon loc_osnap_lat
        % #################################################################
        m_text(-55, 15, 'ATL.','FontSize',14)
    % #####################################################################
% #########################################################################
% #########################################################################



% #########################################################################
% #########################################################################
pos{411}  = [ixs+1.0*ixw+0.4*ixd   iys+0.45*iyw+0.35*iyd    0.3*ixw+0.00*ixd   1.55*iyw+0.65*iyd];
% Panel b: AMOC strength and variability
pos{412}  = [ixs+1.3*ixw+0.4*ixd   iys+0.45*iyw+0.35*iyd    0.7*ixw+0.70*ixd   1.55*iyw+0.65*iyd];
% Panel b bottom: cast count
pos{413}  = [ixs+1.0*ixw+0.4*ixd   iys+0.00*iyw+0.00*iyd    1.0*ixw+0.70*ixd   0.40*iyw+0.10*iyd];
% #########################################################################
% #########################################################################
ylim_bt = 13.5;
ylim_up = 23.9;
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################
subplot('position',pos{411})
    % #####################################################################
    % #####################################################################
    % Annual Mean Streamfunction
    % AMOC at 26N,              Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN;  
    AMOC_main                 = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N              = plot(time_ann_IAP,AMOC_main);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',2.5,'linestyle','-');
    clear AMOC_main AMOC_edge   
    % #####################################################################
    % #####################################################################
    
    
    % #####################################################################
    % Patching of STD of Annual Mean AMOC Strength
    hold on
    hp_1975      = patch([1940 1940 1975 1975],[1 30 30 1],'b','FaceAlpha',0.6);
    set    (hp_1975, 'facecolor',[0.6, 0.6, 0.6],'edgecolor','none')
    alpha  (hp_1975,  0.20);
    uistack(hp_1975, 'bottom')        
    % #####################################################################
    
    
    % #####################################################################
    % #####################################################################
    % #####################################################################
    % Patching of STD of Annual Mean AMOC Strength
    % AMOC Upper Limb, 10N-40N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_IW_Cell(:,1) = NaN;  
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_IW_Cell,2)
        AMOC_time_15_yr(:,k) =    runmean(AMOC_time_IW_Cell(:,k),7);
    end 
    AMOC_time_15_yr(65:86,3) =    runmean(AMOC_time_IW_Cell(65:86,3),7); % Argo
    AMOC_time_15_yr(16:86,4) =    runmean(AMOC_time_IW_Cell(16:86,4),7); % Ishii

    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:length(time_ann_IAP)
        AMOC_time(:,1)=AMOC_time_15_yr(year,:)';
        count=1;
        for k=1:size(AMOC_time_15_yr,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_std(year,1)=std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of +-1*STD
    AMOC_time_ESM_std(:,1) = nanmean(AMOC_time_15_yr(:,:),2) + runmean(AMOC_time_std,2);
    AMOC_time_ESM_std(:,2) = nanmean(AMOC_time_15_yr(:,:),2) - runmean(AMOC_time_std,2);
    clear AMOC_time_std AMOC_time_15_yr
    hp1=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_ESM_std(9:end-6,2)' fliplr(AMOC_time_ESM_std(9:end-6,1)')],'b');
    set(hp1,'facecolor',[0    , 0.447, 0.741],'edgecolor',[0    , 0.447, 0.741],'FaceAlpha',0.17,'EdgeAlpha',0.10)
    clear AMOC_time_ESM_std
    hold on
    % #####################################################################
    
    
    % #####################################################################
    % AMOC Subpolar, 40N-60N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_SP_Cell(:,1) = NaN;  
    hold on
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_SP_Cell,2)
        AMOC_time_15_yr(:,k) =    runmean(AMOC_time_SP_Cell(:,k),7);
    end 
    AMOC_time_15_yr(65:86,3) =    runmean(AMOC_time_SP_Cell(65:86,3),7);
    AMOC_time_15_yr(16:86,4) =    runmean(AMOC_time_SP_Cell(16:86,4),7);
    
    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:length(time_ann_IAP)
        AMOC_time(:,1)=AMOC_time_15_yr(year,:)';
        count=1;
        for k=1:size(AMOC_time_15_yr,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_std(year,1)=std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of +-1*STD
    AMOC_time_ESM_std(:,1) = nanmean(AMOC_time_15_yr(:,:),2) + runmean(AMOC_time_std,2);
    AMOC_time_ESM_std(:,2) = nanmean(AMOC_time_15_yr(:,:),2) - runmean(AMOC_time_std,2);
    clear AMOC_time_std AMOC_time_15_yr
    hp2=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_ESM_std(9:end-6,2)' fliplr(AMOC_time_ESM_std(9:end-6,1)')],'b');
    set(hp2,'facecolor',[0.301, 0.945, 0.933],'edgecolor',[0.301, 0.945, 0.933],'FaceAlpha',0.17,'EdgeAlpha',0.10)
    clear AMOC_time_ESM_std
    hold on
    % #####################################################################
        

    % #####################################################################
    % #####################################################################
    % Reconstructed AMOC Annual Mean Streamfunction
    % AMOC Upper Limb, 10N-40N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_IW_Cell(:,1) = NaN;  
    hold on
    AMOC_main              = smoothdata(nanmean(AMOC_time_IW_Cell(:,1:5),2),'movmean', 15)';
    line_ESM_UPIW          = plot(time_ann_IAP,AMOC_main);    
    set(line_ESM_UPIW,'color',[0.4  , 0.6  , 0.6],'LineWidth',1.0,'linestyle','-');
    clear AMOC_main AMOC_edge
    hold on
    AMOC_main              = smoothdata(nanmean(AMOC_time_IW_Cell(:,1:5),2),'movmean', 15)';
    line_ESM_UPIW          = plot(time_ann_IAP,AMOC_main);    
    set(line_ESM_UPIW,'color',[0.4  , 0.6  , 0.6],'LineWidth',5.5,'linestyle',':');
    clear AMOC_main AMOC_edge
    
    % AMOC Subpolar, 40N-60N,   Ensemble Mean, 15-Year Running Mean
    AMOC_time_SP_Cell(:,1) = NaN;  
    hold on
    AMOC_main              = smoothdata(nanmean(AMOC_time_SP_Cell(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_SPDW          = plot(time_ann_IAP,AMOC_main);    
    set(line_ESM_SPDW,'color',[0.301, 0.745, 0.933],'LineWidth',1.0,'linestyle','-');
    clear AMOC_main AMOC_edge
    hold on
    AMOC_main              = smoothdata(nanmean(AMOC_time_SP_Cell(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_SPDW          = plot(time_ann_IAP,AMOC_main);    
    set(line_ESM_SPDW,'color',[0.301, 0.745, 0.933],'LineWidth',6.0,'linestyle',':');
    clear AMOC_main AMOC_edge
    % #####################################################################
    % #####################################################################
    
    
    % #####################################################################
    % AMOC at 26N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN;  
    hold on
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_26N_decomp,2)
        AMOC_time_15_yr(:,k) =    runmean(AMOC_time_26N_decomp(:,k),7);
    end 
    AMOC_time_15_yr(65:86,3) =    runmean(AMOC_time_26N_decomp(65:86,3),7);
    AMOC_time_15_yr(16:86,4) =    runmean(AMOC_time_26N_decomp(16:86,4),7);

    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:length(time_ann_IAP)
        AMOC_time(:,1)=AMOC_time_15_yr(year,:)';
        count=1;
        for k=1:size(AMOC_time_15_yr,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_std(year,1)=std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of +-1*STD
    AMOC_time_ESM_std(:,1) = nanmean(AMOC_time_15_yr(:,:),2) + runmean(AMOC_time_std,2);
    AMOC_time_ESM_std(:,2) = nanmean(AMOC_time_15_yr(:,:),2) - runmean(AMOC_time_std,2);
    clear AMOC_time_std AMOC_time_15_yr
    hp3=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_ESM_std(9:end-6,2)' fliplr(AMOC_time_ESM_std(9:end-6,1)')],'b');
    set(hp3,'facecolor',[0.950, 0.325, 0.098],'edgecolor',[0.950, 0.325, 0.098],'FaceAlpha',0.30,'EdgeAlpha',0.20)
    clear AMOC_time_ESM_std
    hold on
    % #####################################################################
    
    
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
    line_RAPID_edge      = plot(tme_RAPID_10day(2:3:end-2,1),amoc_sigma_mon_60Mon);
    set(line_RAPID_edge,'color',[0.3, 0.3, 0.3],'LineWidth',  2.5,'linestyle',':'); 
    amoc_sigma_mon_60Mon(     1: 30,1) = NaN;
    amoc_sigma_mon_60Mon(end-29:end,1) = NaN;
    hold on
    line_RAPID             = plot(tme_RAPID_10day(2:3:end-2,1),amoc_sigma_mon_60Mon);
    set(line_RAPID,    'color',[0.1, 0.1, 0.1],'LineWidth',  6.0,'linestyle','-'); 
    % #####################################################################
    % #####################################################################
    
    
    % #####################################################################
    % #####################################################################
    % Reconstructed AMOC Annual Mean Streamfunction
    % AMOC at 26N,              Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN;  
    hold on
    AMOC_main                 = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N              = plot(time_ann_IAP,AMOC_main);                 
    set(line_ESM_26N,'color',   [0.9,   0.3,   0.2],'LineWidth',8.5,'linestyle',':');
    clear AMOC_main AMOC_edge    
    % #########################################################################
    % #########################################################################
    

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
    xlim([1954.5 1975])
    ylim([ylim_bt ylim_up]);
    set(gca,'XTick',1955:10:1975)
    set(gca,'XTickLabel',{'1955','1965','1975'},'fontsize',22)
    set(gca,'YTick',12:1.5:28)
    set(gca,'YTickLabel',{'12','13.5','15','16.5','18','19.5','21','22.5','24','25.5','27'},'fontsize',22)
    grid off
    ylabel('[ Sv ]','color','k','fontsize',22) % left y-axis
    % ##################################################################### 
    % ##################################################################### 
    

% #########################################################################
% #########################################################################
subplot('position',pos{412})
    % #####################################################################
    % #####################################################################
    % Annual Mean Streamfunction
    % AMOC at 26N,              Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN;  
    AMOC_main                 = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N              = plot(time_ann_IAP,AMOC_main);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',6.5,'linestyle','-');
    clear AMOC_main AMOC_edge
    
    % Monthly AMOC at 26N,              Ensemble Mean, 5-Year Running Mean
    AMOC_time_26N_monthly(:,1) = NaN;  
    hold on
    AMOC_main                  = smoothdata(nanmean(AMOC_time_26N_monthly(:,1:5),2),'movmean', 60)'; % Max at 26N
    line_ESM_26N_mon           = plot(time_mon_IAP(1:end-12,1),AMOC_main(1,1:end-12)');                 
    set(line_ESM_26N_mon,'color',[0.7,   0.7,   0.7],'LineWidth',2.5,'linestyle','-');
    clear AMOC_main AMOC_edge    
    % #####################################################################
    % #####################################################################

    
    % #####################################################################
    % #####################################################################
    % Patching of STD of Annual Mean AMOC Strength
    % AMOC Upper Limb, 10N-40N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_IW_Cell(:,1) = NaN;  
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_IW_Cell,2)
        AMOC_time_15_yr(:,k) =    runmean(AMOC_time_IW_Cell(:,k),7);
    end 
    AMOC_time_15_yr(65:86,3) =    runmean(AMOC_time_IW_Cell(65:86,3),7); % Argo
    AMOC_time_15_yr(16:86,4) =    runmean(AMOC_time_IW_Cell(16:86,4),7); % Ishii

    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:length(time_ann_IAP)
        AMOC_time(:,1)=AMOC_time_15_yr(year,:)';
        count=1;
        for k=1:size(AMOC_time_15_yr,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_std(year,1)=std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of +-1*STD
    AMOC_time_ESM_std(:,1) = nanmean(AMOC_time_15_yr(:,:),2) + runmean(AMOC_time_std,2);
    AMOC_time_ESM_std(:,2) = nanmean(AMOC_time_15_yr(:,:),2) - runmean(AMOC_time_std,2);
    clear AMOC_time_std AMOC_time_15_yr
    hp1=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_ESM_std(9:end-6,2)' fliplr(AMOC_time_ESM_std(9:end-6,1)')],'b');
    set(hp1,'facecolor',[0    , 0.447, 0.741],'edgecolor',[0    , 0.447, 0.741],'FaceAlpha',0.17,'EdgeAlpha',0.10)
    clear AMOC_time_ESM_std
    hold on
    % #####################################################################
    
    
    % #####################################################################
    % AMOC Subpolar, 40N-60N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_SP_Cell(:,1) = NaN;  
    hold on
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_SP_Cell,2)
        AMOC_time_15_yr(:,k) =    runmean(AMOC_time_SP_Cell(:,k),7);
    end 
    AMOC_time_15_yr(65:86,3) =    runmean(AMOC_time_SP_Cell(65:86,3),7);
    AMOC_time_15_yr(16:86,4) =    runmean(AMOC_time_SP_Cell(16:86,4),7);

    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:length(time_ann_IAP)
        AMOC_time(:,1)=AMOC_time_15_yr(year,:)';
        count=1;
        for k=1:size(AMOC_time_15_yr,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_std(year,1)=std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of +-1*STD
    AMOC_time_ESM_std(:,1) = nanmean(AMOC_time_15_yr(:,:),2) + runmean(AMOC_time_std,2);
    AMOC_time_ESM_std(:,2) = nanmean(AMOC_time_15_yr(:,:),2) - runmean(AMOC_time_std,2);
    clear AMOC_time_std AMOC_time_15_yr
    hp2=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_ESM_std(9:end-6,2)' fliplr(AMOC_time_ESM_std(9:end-6,1)')],'b');
    set(hp2,'facecolor',[0.301, 0.945, 0.933],'edgecolor',[0.301, 0.945, 0.933],'FaceAlpha',0.17,'EdgeAlpha',0.10)
    clear AMOC_time_ESM_std
    hold on
    % #####################################################################
        

    % #####################################################################
    % #####################################################################
    % Reconstructed AMOC Annual Mean Streamfunction
    % AMOC Upper Limb, 10N-40N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_IW_Cell(:,1) = NaN;  
    hold on
    AMOC_main              = smoothdata(nanmean(AMOC_time_IW_Cell(:,1:5),2),'movmean', 15)';
    line_ESM_UPIW          = plot(time_ann_IAP,AMOC_main);    
    set(line_ESM_UPIW,'color',[0.4  , 0.6  , 0.6],'LineWidth',5.5,'linestyle','-');
    clear AMOC_main AMOC_edge
    
    % AMOC Subpolar, 40N-60N,   Ensemble Mean, 15-Year Running Mean
    AMOC_time_SP_Cell(:,1) = NaN;  
    hold on
    AMOC_main              = smoothdata(nanmean(AMOC_time_SP_Cell(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_SPDW          = plot(time_ann_IAP,AMOC_main);    
    set(line_ESM_SPDW,'color',[0.301, 0.745, 0.933],'LineWidth',6.0,'linestyle','-');
    clear AMOC_main AMOC_edge
    % #####################################################################
    % #####################################################################
    
    
    % #####################################################################
    % AMOC at 26N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN;  
    hold on
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_26N_decomp,2)
        AMOC_time_15_yr(:,k) =    runmean(AMOC_time_26N_decomp(:,k),7);
    end 
    AMOC_time_15_yr(65:86,3) =    runmean(AMOC_time_26N_decomp(65:86,3),7);
    AMOC_time_15_yr(16:86,4) =    runmean(AMOC_time_26N_decomp(16:86,4),7);

    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:length(time_ann_IAP)
        AMOC_time(:,1)=AMOC_time_15_yr(year,:)';
        count=1;
        for k=1:size(AMOC_time_15_yr,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_std(year,1)=std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of +-1*STD
    AMOC_time_ESM_std(:,1) = nanmean(AMOC_time_15_yr(:,:),2) + runmean(AMOC_time_std,2);
    AMOC_time_ESM_std(:,2) = nanmean(AMOC_time_15_yr(:,:),2) - runmean(AMOC_time_std,2);
    clear AMOC_time_std AMOC_time_15_yr
    hp3=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_ESM_std(9:end-6,2)' fliplr(AMOC_time_ESM_std(9:end-6,1)')],'b');
    set(hp3,'facecolor',[0.950, 0.325, 0.098],'edgecolor',[0.950, 0.325, 0.098],'FaceAlpha',0.30,'EdgeAlpha',0.20)
    clear AMOC_time_ESM_std
    hold on
    % #####################################################################
    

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
    line_RAPID_edge      = plot(tme_RAPID_10day(2:3:end-2,1),amoc_sigma_mon_60Mon);
    set(line_RAPID_edge,'color',[0.3, 0.3, 0.3],'LineWidth',  2.5,'linestyle',':'); 
    amoc_sigma_mon_60Mon(     1: 30,1) = NaN;
    amoc_sigma_mon_60Mon(end-29:end,1) = NaN;
    hold on
    line_RAPID             = plot(tme_RAPID_10day(2:3:end-2,1),amoc_sigma_mon_60Mon);
    set(line_RAPID,    'color',[0.1, 0.1, 0.1],'LineWidth',  6.0,'linestyle','-'); 
    % #####################################################################
    % #####################################################################
    

    % #####################################################################
    % #####################################################################
    % Reconstructed AMOC Annual Mean Streamfunction
    % AMOC at 26N,              Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN;  
    hold on
    AMOC_main                 = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N              = plot(time_ann_IAP,AMOC_main);                 
    set(line_ESM_26N,'color',   [0.9,   0.3,   0.2],'LineWidth',8.5,'linestyle','-');
    clear AMOC_main AMOC_edge    
    % #########################################################################
    % #########################################################################
    
    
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
    leg=legend([line_ESM_26N line_ESM_UPIW line_ESM_SPDW line_RAPID line_FW2015 line_25N_1957 line_25Nmax_1957 line_OSNAP],...
                  'AMOC at 26\circN',...
                  'AMOC within 10\circN-40\circN',...
                  'Subpolar AMOC',...
                  'RAPID 26\circN array',...
                  'Satellite altimetry',...
                  'Hydrographic sections at 25\circN',...
                  'Max. streamfunction at 25\circN',...
                  'OSNAP subpolar array',...
                  'Location','northeast','fontsize',16,'Orientation','vertical','NumColumns',1); %line_IW_IAPv4 'AMOC-upper limb, IAPv4',...
    set(leg,'fontsize',16)
    hold on
    legend('boxoff')
    % #####################################################################


    % ##################################################################### 
    xlim([1975 2025.1])
    ylim([ylim_bt ylim_up]);
    set(gca,'XTick',1950:10:2020)
    set(gca,'XTickLabel',{'1950','1960','1970','1980','1990','2000','2010','2020'},'fontsize',22)
    set(gca,'YTick',12:1.5:28)
    set(gca,'YTickLabel',[],'fontsize',22)
    grid off
    title('b. AMOC strength and variability                           ','color','k','fontsize',24)
    % ##################################################################### 
    % ##################################################################### 

    
    
% #########################################################################
% #########################################################################
 pos{4131}  = [ixs+1.0*ixw+0.4*ixd   iys+0.00*iyw+0.00*iyd    0.3*ixw+0.00*ixd   0.38*iyw+0.10*iyd];
 pos{4132}  = [ixs+1.3*ixw+0.4*ixd   iys+0.00*iyw+0.00*iyd    0.7*ixw+0.70*ixd   0.38*iyw+0.10*iyd];
% #########################################################################
% #########################################################################
subplot('position',pos{4131})
    % #####################################################################
    % AMOC AND ATLANTIC BASIN MASKC:
      disp('Basin Mask#')
      load('heat_content_anomaly_0-2000_pentad_Levitus2012.mat',...
            'lon_Lev','lat_Lev','basin_mask')
      basin_mask_AO=basin_mask; clear basin_mask
      basin_mask_AO(basin_mask_AO>1)=NaN;
      basin_mask_AO(basin_mask_AO<1)=NaN;

      basin_mask_AO(1:80,   :)=NaN; % 100W
      basin_mask_AO(210:end,:)=NaN; %  30E
      % Set 70N as the Northern Boundary
      basin_mask_AO(80:95,155:162)=NaN;
      AMOC_idx_mon     = repmat(basin_mask_AO,[1,1,1]);
      clear basin_mask_AO
    % #####################################################################

    % #####################################################################
    % 1. TS cast count for all profiles
    cd('/Users/z5195509/Documents/Data/WOD23')
    load('WOD23_Cast_Count_TS_1deg_lon_lat_1900_2025.mat','N_T','N_S','N_TS','N_T_type','N_S_type','N_TS_type','lon_grid','lat_grid','year_grid','data_type')
    lon_WOD23 = lon_grid'; clear lon_grid
    lat_WOD23 = lat_grid'; clear lat_grid

    % 1.1 As a function of time, 26N - 70N
    count_yr = 1;
    for year = 1900 : 1: 2025
        % Area-avergaed cast count per 1-deg grid per year
        N_TS_temp = (N_T(:,:,count_yr).*AMOC_idx_mon);
        N_TS_ann(count_yr,1) = nanmean(nanmean(N_TS_temp(:,117:161) ,2) ,1); % Spatial mean cast count per 1-degree grid cell, with unsampled grid cells counted as zero.
        clear Sxy_temp N_TS_temp

        N_TS_temp = (N_S(:,:,count_yr).*AMOC_idx_mon);
        N_TS_ann(count_yr,2) = nanmean(nanmean(N_TS_temp(:,117:161) ,2) ,1);
        clear Sxy_temp N_TS_temp  

        N_TS_temp = (N_TS(:,:,count_yr).*AMOC_idx_mon);
        N_TS_ann(count_yr,3) = nanmean(nanmean(N_TS_temp(:,117:161) ,2) ,1);
        clear Sxy_temp N_TS_temp
        
        N_T_type_temp             = (N_T_type(:,:,count_yr,:).*AMOC_idx_mon);
        N_TS_ann_type(count_yr,:) = nanmean(nanmean(N_T_type_temp(:,117:161,:) ,2) ,1);
        clear Sxy_temp N_T_type_temp        
    count_yr = count_yr + 1;
    end 
    

    % #########################################################################
    % 3. TS cast count for profiles deeper than 700 m
    cd('/Users/z5195509/Documents/Data/WOD23')
    load('WOD23_Cast_Count_T_S_TS_700m_1deg_lon_lat_1900_2025.mat','N_T_700','N_S_700','N_TS_700','N_T_700_type','N_S_700_type','N_TS_700_type','lon_grid','lat_grid','year_grid','data_type')
    lon_WOD23 = lon_grid'; clear lon_grid
    lat_WOD23 = lat_grid'; clear lat_grid

    % 3.1 As a function of time, 26N - 70N
    count_yr = 1;
    for year = 1900 : 1: 2025
        % Area-avergaed cast count per 1-deg grid per year
        N_TS_temp = (N_T_700(:,:,count_yr).*AMOC_idx_mon);
        N_TS_700m_ann(count_yr,1) = nanmean(nanmean(N_TS_temp(:,117:161) ,2) ,1);
        clear Sxy_temp N_TS_temp

        N_TS_temp = (N_S_700(:,:,count_yr).*AMOC_idx_mon);
        N_TS_700m_ann(count_yr,2) = nanmean(nanmean(N_TS_temp(:,117:161) ,2) ,1);
        clear Sxy_temp N_TS_temp  

        N_TS_temp = (N_TS_700(:,:,count_yr).*AMOC_idx_mon);
        N_TS_700m_ann(count_yr,3) = nanmean(nanmean(N_TS_temp(:,117:161) ,2) ,1);
        clear Sxy_temp N_TS_temp
        
        N_T_type_temp                  = (N_T_700_type(:,:,count_yr,:).*AMOC_idx_mon);
        N_TS_700m_ann_type(count_yr,:) = nanmean(nanmean(N_T_type_temp(:,117:161,:) ,2) ,1);
        clear Sxy_temp N_T_type_temp        
    count_yr = count_yr + 1;
    end 
    % #########################################################################
 

    % #########################################################################
    % 3.3 Cast-count time series: bars
        bar_T = bar((1900:2025)', (N_TS_ann     (:,1)).^(1/3), 1.0, 'FaceColor',[0.6, 0.6, 0.6], 'EdgeColor','none', 'FaceAlpha',0.45);
        hold on
        bar_S = bar((1900:2025)', (N_TS_700m_ann(:,1)).^(1/3), 1.0, 'FaceColor',[0.4, 0.4, 0.4], 'EdgeColor','none', 'FaceAlpha',0.5);
        hold on
        bar_xbtctd = bar((1900:2025)', (nansum([N_TS_ann_type(:,2),N_TS_ann_type(:,10)],2)).^(1/3), 1.0, 'FaceColor','none', 'EdgeColor',[0.2, 0.4, 0.6], 'FaceAlpha',0.2);
        hold on 
    % #########################################################################

      leg1 = legend(gca,[bar_T bar_S bar_xbtctd], ...
                  'All profiles',...
                  '\geq700 m',...
                  'XBT&CTD',...
                  'Location','northwest','FontSize',16,'Orientation','vertical','NumColumns',1);
      legend(gca,'boxoff')
      set(leg1,'FontSize',16)
    
      xlim([1954.5 1975])
      set(gca,'XTick',1955:10:1975)
      set(gca,'XTickLabel',{'1955','1965','1975'},'fontsize',22)
      
      ytick_count = [0 1 5 20 50];
      ylim([0 (50).^(1/3)])
      set(gca,'YTick',ytick_count.^(1/3))
      set(gca,'YTickLabel',{'0','1','5','20','50'},'fontsize',20)
      set(gca,'tickdir','in','box','on')
      grid on
      box  on
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.15,'GridLineStyle','-')
      ylabel(' Cast count per 1\circ ','color','k','fontsize',20) % left y-axis

      
subplot('position',pos{4132})
    % #########################################################################
    % Cast-count time series: bars
    % #########################################################################
        bar_T = bar((1900:2025)', (N_TS_ann     (:,1)).^(1/3), 1.0, 'FaceColor',[0.6, 0.6, 0.6], 'EdgeColor','none', 'FaceAlpha',0.45);
        hold on
        bar_S = bar((1900:2025)', (N_TS_700m_ann(:,1)).^(1/3), 1.0, 'FaceColor',[0.4, 0.4, 0.4], 'EdgeColor','none', 'FaceAlpha',0.5);
        hold on
        bar_xbtctd = bar((1900:2025)', (nansum([N_TS_ann_type(:,2),N_TS_ann_type(:,10)],2)).^(1/3), 1.0, 'FaceColor','none', 'EdgeColor',[0.2, 0.4, 0.6], 'FaceAlpha',0.2);
        hold on 
    % #########################################################################

      xlim([1975 2025.1])
      set(gca,'XTick',1950:10:2020)
      set(gca,'XTickLabel',{'1950','1960','1970','1980','1990','2000','2010','2020'},'fontsize',22)
      
      ytick_count = [0 1 5 20 50];
      ylim([0 (50).^(1/3)])
      set(gca,'YTick',ytick_count.^(1/3))
      set(gca,'YTickLabel',[])
      set(gca,'tickdir','in','box','on')
      grid on
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.15,'GridLineStyle','-')
      box  on
      xlabel(' Year                                     ','color','k','fontsize',22) 
    % #####################################################################
    % #####################################################################
% #########################################################################
% #########################################################################
 
    

% #########################################################################
% #########################################################################
    % Argo ERA: ###########################################################
        argo=annotation('textarrow',[ixs+1.820*ixw+0.8*ixd ixs+2.0*ixw+1.08*ixd], [iys+0.05*iyw+0*iyd iys+0.05*iyw+0*iyd],'String','Argo era ','fontsize',15,'color',[0.835, 0.278, 0.184],'FontWeight','bold','fontname','Helvetica');
        argo.LineStyle='-';
        argo.LineWidth=0.5;
    % #####################################################################
        
    % WOCE ERA: ###########################################################
        woce=annotation('doublearrow',[ixs+1.37*ixw+ixd ixs+1.558*ixw+ixd], [iys+0.03*iyw+0*iyd iys+0.03*iyw+0*iyd]);
        woce.LineStyle='-';
        woce.LineWidth=0.9;
        woce.Color=[0.929, 0.694, 0.125];
        text(1991.7,ylim_bt+0.05*(ylim_up-ylim_bt)-13.4,'WOCE era','fontsize',15,'color',[0.929, 0.694, 0.125],'FontWeight','bold','fontname','Helvetica')
    % #####################################################################

    % CBT and CTD: ########################################################
        xbt=annotation('textarrow',[ixs+1.3*ixw+0.4*ixd ixs+1.368*ixw+ixd], [iys+0.03*iyw+0*iyd iys+0.03*iyw+0*iyd],'String',' ','fontsize',15,'color',[0.2, 0.4, 0.6],'FontWeight','bold','fontname','Helvetica');
        xbt.LineStyle='-';
        xbt.LineWidth=0.5;
        text(1975.5,ylim_bt+0.05*(ylim_up-ylim_bt)-13.4,'XBT, CTD','fontsize',15,'color',[0.2, 0.4, 0.6],'FontWeight','bold','fontname','Helvetica')
    % #####################################################################
    
    % Pre-1980: ###########################################################
        l1980=annotation('doublearrow',[ixs+1.0*ixw+0.4*ixd ixs+1.295*ixw+0.4*ixd], [iys+0.03*iyw+0*iyd iys+0.03*iyw+0*iyd]);
        l1980.LineStyle='-';
        l1980.LineWidth=0.5;
        l1980.Color=[0.2, 0.2, 0.8323]; %[0.201, 0.645, 0.833];
        text(1962,ylim_bt+0.05*(ylim_up-ylim_bt)-13.4,'Sparse hist. obs.','fontsize',15,'color',[0.2, 0.2, 0.8323],'FontWeight','bold','fontname','Helvetica')
    % #####################################################################
    % #####################################################################
    
    
% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction/')
% #########################################################################
% #########################################################################

