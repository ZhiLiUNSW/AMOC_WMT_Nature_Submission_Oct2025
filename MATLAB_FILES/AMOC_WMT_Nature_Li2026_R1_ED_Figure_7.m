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
%% EXTENDED DATA FIGURE 7 
clc; clear

% #########################################################################
% #########################################################################
time_ann = (1960 :1: 2025)';
cd('/Users/**/3_Meridional_Transects/')
load(['cal_ATL_Basin_Zonal_TS_Density_V7_1_IAPv42_Annual_19602025.mat'],...
      'gamma_ATL_ann','CT_ATL_ann','SA_ATL_ann',...
      'AMOC_idx_mon','lon_IAP','lat_IAP','dep_IAP','time_ann')
% #########################################################################

% Climatology over 2004-2025
gamma_ATL_ann     = nanmean( gamma_ATL_ann(:,:,45:end),3);
CT_ATL_ann        = nanmean(    CT_ATL_ann(:,:,45:end),3);
SA_ATL_ann        = nanmean(    SA_ATL_ann(:,:,45:end),3);

% Interpolate to regular depth intervals to enable mapping correctly
[lat_org,depth_org]  = meshgrid(lat_IAP, dep_IAP);
[lat0,depth0]        = meshgrid(lat_IAP, (5:10:6000)');
gamma_ATL_ann_map    = griddata(lat_org,depth_org,   gamma_ATL_ann(:,:)',lat0,depth0,'linear');
CT_ATL_ann_map       = griddata(lat_org,depth_org,      CT_ATL_ann(:,:)',lat0,depth0,'linear');
SA_ATL_ann_map       = griddata(lat_org,depth_org,      SA_ATL_ann(:,:)',lat0,depth0,'linear');
clear lat0 depth0 lat_org depth_org gamma_ATL_ann CT_ATL_ann SA_ATL_ann ohc_ATL_ann
dep_gamma = (5:10:6000)';
% #########################################################################
% #########################################################################
    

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
cd('/Users/**/8_AMOC_Streamfunction_Z_convt/')
load(['cal_AMOC_Z_Streamfunction_V4_ESM_Observations_Z_Convt_2_IAPv42_Annual_Gam_19402023.mat'],...
      'gamma_lat_minmax_ann','dep_IAP','lon_IAP','lat_IAP','time_ann')
% #########################################################################
% #########################################################################
AMOCyg_F_trend  (AMOCyg_F_trend==0) = NaN;
for lat_num = 1:size(AMOCyg_F_trend,2)
    AMOCyg_lat   = squeeze(AMOCyg_F_trend(:,lat_num));
    % min density at each latitude
    AMOCyg_lat(dens_rag_005 < min(squeeze(gamma_lat_minmax_ann(lat_num,1,65:84))))=NaN;
    % max density at each latitude
    AMOCyg_lat(dens_rag_005 > max(squeeze(gamma_lat_minmax_ann(lat_num,2,65:84))))=NaN;
    AMOCyg_F_trend(:,lat_num) = AMOCyg_lat;
    clear AMOCyg_lat
end
% #########################################################################


% #########################################################################
AMOCyg_N_trend  (AMOCyg_N_trend==0) = NaN;
for lat_num = 1:size(AMOCyg_N_trend,2)
    AMOCyg_lat   = squeeze(AMOCyg_N_trend(:,lat_num));
    % min density at each latitude
    AMOCyg_lat(dens_rag_005 < min(squeeze(gamma_lat_minmax_ann(lat_num,1,65:84))))=NaN;
    % max density at each latitude
    AMOCyg_lat(dens_rag_005 > max(squeeze(gamma_lat_minmax_ann(lat_num,2,65:84))))=NaN;
    AMOCyg_N_trend(:,lat_num) = AMOCyg_lat;
    clear AMOCyg_lat
end
% #########################################################################


% #########################################################################
AMOCyg_V_trend  (AMOCyg_V_trend==0) = NaN;
for lat_num = 1:size(AMOCyg_V_trend,2)
    AMOCyg_lat   = squeeze(AMOCyg_V_trend(:,lat_num));
    % min density at each latitude
    AMOCyg_lat(dens_rag_005 < min(squeeze(gamma_lat_minmax_ann(lat_num,1,65:84))))=NaN;
    % max density at each latitude
    AMOCyg_lat(dens_rag_005 > max(squeeze(gamma_lat_minmax_ann(lat_num,2,65:84))))=NaN;
    AMOCyg_V_trend(:,lat_num) = AMOCyg_lat;
    clear AMOCyg_lat
end
% #########################################################################


% #########################################################################
AMOCyg_dM_trend  (AMOCyg_dM_trend==0) = NaN;
for lat_num = 1:size(AMOCyg_dM_trend,2)
    AMOCyg_lat   = squeeze(AMOCyg_dM_trend(:,lat_num));
    % min density at each latitude
    AMOCyg_lat(dens_rag_005 < min(squeeze(gamma_lat_minmax_ann(lat_num,1,65:84))))=NaN;
    % max density at each latitude
    AMOCyg_lat(dens_rag_005 > max(squeeze(gamma_lat_minmax_ann(lat_num,2,65:84))))=NaN;
    AMOCyg_dM_trend(:,lat_num) = AMOCyg_lat;
    clear AMOCyg_lat
end
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################
   figure('Color',[1 1 1]);  %create a new figure of white color background
   clc
   ixs = 0.12; ixe = 0.12;  ixd = 0.07; ixw = (1-ixs-ixe-0*ixd)/1;
   iys = 0.07; iye = 0.05;  iyd = 0.08; iyw = (1-iys-iye-1*iyd)/2;
   pos{11}  = [ixs          iys+1*iyw+1*iyd   1*ixw  1.0*iyw]; 
   pos{21}  = [ixs          iys+0*iyw+0*iyd   1*ixw  1.0*iyw]; 
   
    clear color color0 
    color=cbrewer('div', 'RdBu', 12,'pchip');
    color0(1:size(color,1),:)=color(size(color,1):-1:1,:);
    color0(2:6,:)=(color0(2:6,:)+color0(1:5,:))./2;
    color0(6,:)=(color0(6,:)+color0(5,:))./2;
% #########################################################################
   


% #########################################################################
% #########################################################################
% Salinity
subplot('position',pos{11})
      imagesc(lat_IAP,dep_gamma(:,1),(SA_ATL_ann_map),'AlphaData',~isnan(SA_ATL_ann_map));

      % ################################################################### 
      % Mark the mooring arrays
      % ################################################################### 
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_IW_26N      = plot(26*ones(length((5:10:6000)')),(5:10:6000)');
      set(line_IW_26N,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      text(27.0,2400, 'RAPID (26\circN)','fontsize',16,'FontWeight','normal'); 
      hold on 
      line_UP_26N_tri  = plot(26,2500,'^','MarkerSize',20,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5);      
      hold on
      line_UP_26N_cir  = plot(26,0,'.','MarkerSize',20,'MarkerFaceColor', [0.9, 0.1, 0.1],'MarkerEdgeColor', [0.9, 0.1, 0.1]);
      set(line_UP_26N_cir,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 

      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_IW_53N      = plot(53*ones(length((5:10:6000)')),(5:10:6000)');
      set(line_IW_53N,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      text(54.0,2400, 'OSNAP','fontsize',16,'FontWeight','normal'); 
      hold on 
      line_UP_53N_tri  = plot(53,2500,'^','MarkerSize',20,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      hold on 
      line_UP_53N_cir  = plot(53,0,'.','MarkerSize',20,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.301, 0.745, 0.933]);
      set(line_UP_53N_cir,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      
      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_IW_345S      = plot(-34.5*ones(length((5:10:6000)')),(5:10:6000)');
      set(line_IW_345S,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      text(-33.5,2400, 'SAMBA (34.5\circS)','fontsize',16,'FontWeight','normal'); 
      hold on 
      line_UP_345S_tri  = plot(-34.5,2500,'^','MarkerSize',20,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      hold on 
      line_UP_345S_cir  = plot(-34.5,0,'.','MarkerSize',20,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.7, 0.2]);
      set(line_UP_345S_cir,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      % ################################################################### 
      
      
      % ###################################################################
      % Add arrow annotations to indicate the AMOC upper and lower branches
        annotation('arrow', [ixs+0.46*ixw ixs+0.52*ixw],  [iys+1.74*iyw+iyd iys+1.74*iyw+iyd],'Color', [0.2, 0.4, 0.8], 'LineWidth', 4.5,'Linestyle','-','HeadWidth', 18, 'HeadLength',18);
        
        annotation('arrow', [ixs+0.58*ixw ixs+0.52*ixw],  [iys+1.25*iyw+iyd iys+1.25*iyw+iyd],'Color', [0.8, 0.4, 0.4], 'LineWidth', 4.5,'Linestyle','-','HeadWidth', 18, 'HeadLength',18);
      % ###################################################################  
       
      
      
      % ###################################################################
      % AMOC Streamfunction in Depth Space
      % #########################################################################
      cd('/Users/**/8_AMOC_Streamfunction_Z_convt/')
      load('cal_AMOC_Z_Streamfunction_V4_ESM_Observations_Z_Convt_ESM.mat','AMOCyz_ESM_005_map','lat_IAP','dep_gamma','time_ann_IAP')
      % #########################################################################
      % ###################################################################
      % STMW cell in SA
      hold on 
      [C_STMW_SA,h_STMW_SA]=contour(lat_IAP(1:75,1),dep_gamma(1:end,1),smooth2a(nanmean(nanmean(AMOCyz_ESM_005_map(:,1:75,65:84,4),4),3),3,2)./1e6,[-2 -2],'k-');
      set(h_STMW_SA,'color',[0.929, 0.694, 0.125],'linewidth',3.5);
      v_STMW_SA = -2;
      clabel(C_STMW_SA,h_STMW_SA,v_STMW_SA,'labelspacing',600,'fontsize',16,'color',[0.929, 0.694, 0.125])   
      hold on 

      % ###################################################################
      % Intermediate-Deep Water Cell: Dashed 90S-90N
      AMOCyz_AAIW = nanmean(nanmean(AMOCyz_ESM_005_map(:,:,65:84,:),4),3);
      AMOCyz_AAIW (gamma_ATL_ann_map<=26.5) = NaN;
      hold on 
      [C_AAIW_cell,h_AAIW_cell]=contour(lat_IAP,dep_gamma(1:end),smooth2a(AMOCyz_AAIW,4,2)./1e6,[ 9  9],'k--');
      set(h_AAIW_cell,'color',[.8 .1 .1],'linewidth',6.0);
      v_AAIW_cell = [];
      clabel(C_AAIW_cell,h_AAIW_cell,v_AAIW_cell,'labelspacing',1500,'fontsize',16,'color',[.8 .2 .2])   
      
      % Intermediate-Deep Water Cell: Solid from 34.5S
      AMOCyz_AAIW = nanmean(nanmean(AMOCyz_ESM_005_map(:,:,65:84,:),4),3);
      AMOCyz_AAIW (gamma_ATL_ann_map<=26.5) = NaN;
      AMOCyz_AAIW = smooth2a(AMOCyz_AAIW,4,2);
      AMOCyz_AAIW (:,1:55) = NaN;
      hold on 
      [C_AAIW_cell2,h_AAIW_cell2]=contour(lat_IAP,dep_gamma(1:end),AMOCyz_AAIW./1e6,[ 9  9],'k-');
      set(h_AAIW_cell2,'color',[.8 .1 .1],'linewidth',6.0);
      v_AAIW_cell2 = [];
      clabel(C_AAIW_cell2,h_AAIW_cell2,v_AAIW_cell2,'labelspacing',1500,'fontsize',16,'color',[.8 .2 .2])   
      % ###################################################################
      
      % STMW cell in NA
      AMOCyz_STMW_NA = nanmean(nanmean(AMOCyz_ESM_005_map(:,:,65:84,:),4),3);
      AMOCyz_STMW_NA (gamma_ATL_ann_map>=26.65) = NaN;
      hold on 
      [C_STMW_NA,h_STMW_NA]=contour(lat_IAP,dep_gamma(1:end),smooth2a(AMOCyz_STMW_NA,4,2)./1e6,[ 9.5  9.5],'k-');
      set(h_STMW_NA,'color',[0.929, 0.694, 0.125],'linewidth',3.5);
      v_STMW_NA = [];
      clabel(C_STMW_NA,h_STMW_NA,v_STMW_NA,'labelspacing',1500,'fontsize',18,'color',[0.929, 0.694, 0.125])  


      % My AUTO ARROW FACTORY 
      % AAIW Cell
      annotation('arrow', [ixs+0*ixw+0*ixd+(     C_AAIW_cell(1,53)+77)/147 .*ixw    ixs+0*ixw+0*ixd+(C_AAIW_cell(1,54)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,53))   /2500.*iyw    iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,54))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 4,'Linestyle','-','HeadWidth', 22, 'HeadLength',20);
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_AAIW_cell(1,121)+77)/147.*ixw     ixs+0*ixw+0*ixd+(C_AAIW_cell(1,122)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,121))/2500.*iyw  iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,122))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 4,'Linestyle','-','HeadWidth', 22, 'HeadLength',20);
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_AAIW_cell(1,234)+77)/147.*ixw     ixs+0*ixw+0*ixd+(C_AAIW_cell(1,235)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,234))/2500.*iyw  iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,235))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 4,'Linestyle','-','HeadWidth', 22, 'HeadLength',20);
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_AAIW_cell(1,322)+77)/147.*ixw     ixs+0*ixw+0*ixd+(C_AAIW_cell(1,324)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,322))/2500.*iyw  iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,324))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 4,'Linestyle','-','HeadWidth', 22, 'HeadLength',20);
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_AAIW_cell(1,413)+77)/147.*ixw     ixs+0*ixw+0*ixd+(C_AAIW_cell(1,414)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,413))/2500.*iyw  iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,414))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 4,'Linestyle','-','HeadWidth', 22, 'HeadLength',20);  
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_AAIW_cell(1,529)+77)/147.*ixw     ixs+0*ixw+0*ixd+(C_AAIW_cell(1,530)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,529))/2500.*iyw  iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,530))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 4,'Linestyle','-','HeadWidth', 24, 'HeadLength',18);  
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_AAIW_cell(1,652)+77)/147.*ixw     ixs+0*ixw+0*ixd+(C_AAIW_cell(1,653)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,652))/2500.*iyw  iys+1*iyw+1*iyd+(2500-C_AAIW_cell(2,653))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 4,'Linestyle','-','HeadWidth', 24, 'HeadLength',18);  
                      
      % SA STMW Cell
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_STMW_NA(1,2)+77)/147.*ixw         ixs+0*ixw+0*ixd+(C_STMW_NA(1,3)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_STMW_NA(2,2))/2500.*iyw      iys+1*iyw+1*iyd+(2500-C_STMW_NA(2,3))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 2,'Linestyle','-','HeadWidth', 18, 'HeadLength',15);  
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_STMW_NA(1,46)+77)/147.*ixw        ixs+0*ixw+0*ixd+(C_STMW_NA(1,47)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_STMW_NA(2,46))/2500.*iyw     iys+1*iyw+1*iyd+(2500-C_STMW_NA(2,47))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 2,'Linestyle','-','HeadWidth', 18, 'HeadLength',15); 
                      
      % NA STMW Cell
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_STMW_SA(1,117)+77)/147.*ixw       ixs+0*ixw+0*ixd+(C_STMW_SA(1,118)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_STMW_SA(2,117))/2500.*iyw    iys+1*iyw+1*iyd+(2500-C_STMW_SA(2,118))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 2,'Linestyle','-','HeadWidth', 18, 'HeadLength',15);  
      annotation('arrow', [ixs+0*ixw+0*ixd+(C_STMW_SA(1,151)+77)/147.*ixw       ixs+0*ixw+0*ixd+(C_STMW_SA(1,152)+77)/147.*ixw],...
                          [iys+1*iyw+1*iyd+(2500-C_STMW_SA(2,151))/2500.*iyw    iys+1*iyw+1*iyd+(2500-C_STMW_SA(2,152))/2500.*iyw],...
                          'Color', [0.2, 0.2, 0.2], 'LineWidth', 2,'Linestyle','-','HeadWidth', 18, 'HeadLength',15);            
      % ################################################################### 
      

      % ################################################################### 
      % Density/depth with the max stremfunction
      cd('/Users/**/8_AMOC_Streamfunction/')
      load('plot_AMOC_Streamfunction_V4_Ensemble_Observations_AMOC-IW_Cells_v2_3_AMOC_Decomposition_005Bin_2_Density_of_MaxStrf.mat',...
           'AMOC_density_max_strf_ESM_20042023')
      for lat_num = 28:160%length(lat_IAP)
          if isnan(AMOC_density_max_strf_ESM_20042023(lat_num,2)) == 0 && sum(isnan(gamma_ATL_ann_map(:,lat_num))==0) >=1
              dep_max_strf(lat_num,1) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,2)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,2))));
              dep_max_strf(lat_num,2) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,1)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,1))));
              dep_max_strf(lat_num,3) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,3)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,3))));
              dep_max_strf(lat_num,4) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,4)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,4))));
              dep_max_strf(lat_num,5) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,5)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,5))));
              dep_max_strf(dep_max_strf==0) = NaN;
              dep_max_strf = round(nanmean(dep_max_strf(:,1),2));
              hold on  
              line_max_strf =plot(lat_IAP(lat_num),dep_gamma(dep_max_strf(lat_num,1),1),'-+','MarkerSize',12);
              set(line_max_strf,'color',[.6 .6 .6], 'LineWidth', 3.0);
          end
      end
      clear lat_num AMOC_density_max_strf_ESM_20042023 dep_max_strf
      % ################################################################### 
      

      % ###################################################################
      % Add text on Subtropical and Subpolar Cells, and IW
      text( 22.0, 140, 'STMW','fontsize',15,'FontWeight','normal');
      text(-34.0, 170, 'STMW','fontsize',15,'FontWeight','normal');

      text(-48,   150, 'SAMW and AAIW','fontsize',18,'FontWeight','normal','rotation',-46);
            
      text( 45.5,1250, 'LSW and NADW', 'fontsize',18,'FontWeight','normal'); 
               
      text(  0,   800,'\Psi_{max}',    'fontsize',19,'Color', [0.1, 0.1, 0.1])
      % ###################################################################  
      
      
      xlim([-77 70])
      ylim([0 2500])
      set(gca,'XTick',-60:20:80)
      set(gca,'XTickLabel',{'60\circS','40\circS','20\circS','0\circ','20\circN','40\circN','60\circN','80\circN'},'FontSize',20)
      set(gca,'YTick',0:500:2500)
      set(gca,'YTickLabel',{'0','500','1000','1500','2000','2500'},'FontSize',20)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([34.2 36]);
      title('a. Atlantic basin salinity (2004-2025)','fontsize',22,'FontWeight','bold')

      ylabel(['Depth [m]'],'FontSize',20)  
     
      hBar1 = colorbar('EastOutside');
      get(hBar1, 'Position') ;
      set(hBar1, 'Position', [ixs+1.0*ixw+0.010 iys+1.1*iyw+1*iyd 0.012 0.8*iyw+0*iyd]);
      set(hBar1,'ytick',34.2:0.3:36,'yticklabel',{'34.2','34.5','34.8','35.1','35.4','35.7','36.0'},'fontsize',20,'FontName','Arial','LineWidth',1.2,'TickLength',0.059);
      
      ylabel(hBar1, '[ g kg^{-1} ]','rotation',90,'FontSize',20);
% #########################################################################  
% #########################################################################   
    


% #########################################################################
% #########################################################################
   %figure('Color',[1 1 1]);  %create a new figure of white color background
   ixs = 0.12; ixe = 0.12;  ixd = 0.015; ixw = (1-ixs-ixe-2*ixd)/3;
   iys = 0.07; iye = 0.05;  iyd = 0.080; iyw = (1-iys-iye-1*iyd)/2;

   pos{11}  = [ixs+0*ixw+0*ixd  iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   pos{12}  = [ixs+1*ixw+1*ixd  iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   pos{13}  = [ixs+2*ixw+2*ixd  iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   pos{14}  = [ixs+3*ixw+3*ixd  iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   
   pos{31}  = [ixs+0*ixw+0*ixd  iys+0.60*iyw+0*iyd ixw 0.40*iyw]; 
   pos{32}  = [ixs+0*ixw+0*ixd  iys+0.00*iyw+0*iyd ixw 0.60*iyw];
   
   pos{41}  = [ixs+1*ixw+1*ixd  iys+0.60*iyw+0*iyd ixw 0.40*iyw]; 
   pos{42}  = [ixs+1*ixw+1*ixd  iys+0.00*iyw+0*iyd ixw 0.60*iyw]; 
   
   pos{51}  = [ixs+2*ixw+2*ixd  iys+0.60*iyw+0*iyd ixw 0.40*iyw];
   pos{52}  = [ixs+2*ixw+2*ixd  iys+0.00*iyw+0*iyd ixw 0.60*iyw];
   
    clear color color0 
    color0=cbrewer('div', 'RdBu', 40,'pchip');
    color0=color0(size(color0,1):-1:1,:);
% #########################################################################
   


% #########################################################################
% #########################################################################
subplot('position',pos{31})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOCyg_N_trend./1e6.*10,1,1),'AlphaData',~isnan(AMOCyg_N_trend));

      % ###################################################################
      % Contours
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',1.5);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',1.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',1.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])   
      % ###################################################################
          
      xlim([-36 70])
      ylim([22.5 26.5])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',[],'FontSize',20)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',{'21','22','23','24','25','26','27','28'},'FontSize',20)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-0.8 0.8]);   
      title('b. Meso. mixing trend','fontsize',22,'FontWeight','bold')
      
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
      
      
subplot('position',pos{32})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOCyg_N_trend./1e6.*10,1,1),'AlphaData',~isnan(AMOCyg_N_trend));

      % ###################################################################
      % Contours
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',1.5);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(116:end),nanmean(AMOCyg_ESM_005(116:end,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:114),nanmean(AMOCyg_ESM_005(1:114,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',1.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',1.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])   
      % ###################################################################
          
      
      % ###################################################################
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on
      line_UP_26N_tri  = plot(26,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.9, 0.1, 0.1]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(29.5,28.24, 'RAPID','fontsize',16,'FontWeight','normal'); 
    
      % SAMBA 34.5S 0-6000 m / bottom
      hold on
      line_UP_345S_tri  = plot(-34.5,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.2, 0.7, 0.2], 'MarkerEdgeColor', [0.2, 0.7, 0.2]);
      set(line_UP_345S_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(-31.5,28.24, 'SAMBA','fontsize',16,'FontWeight','normal'); 
      
      % OSNAP 53N 0-6000 m / bottom
      hold on
      line_UP_53N_tri  = plot(53,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.301, 0.745, 0.933]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(56.0,28.24, 'OSNAP','fontsize',16,'FontWeight','normal'); 
      % ###################################################################
      
      % ################################################################### 
      % ###################################################################
      % Density with the max stremfunction, 1975-2000 vs 2004-2025, from ISHII data
      AMOC_SFygtn_ESM_005_LOW = AMOC_SFygtn_ESM_005; 
      AMOC_SFygtn_ESM_005_LOW  (AMOC_SFygtn_ESM_005_LOW    ==0) = NaN;
      % 1975-2000
      AMOC_ESM_005 = nanmean(nanmean(AMOC_SFygtn_ESM_005_LOW(:,:,36:61,4),4),3)./1e6;
      for lat_num = 28:2:160
          if  sum(isnan(AMOC_ESM_005(:,lat_num))==0) >=1
              max_temp  =  find(AMOC_ESM_005(:,lat_num) == max(AMOC_ESM_005(112:140,lat_num)));
              hold on  
              line_max_strf =plot(lat_IAP(lat_num),dens_rag_005(max_temp,1),'-+','MarkerSize',9);
              set(line_max_strf,'color',[0, 0.447, 0.741], 'LineWidth', 2.5);
              clear max_temp
          end
      end
      clear lat_num AMOC_density_max_strf_ESM_20042023 AMOC_ESM_005
      
      % 2004-2025
      AMOC_ESM_005 = nanmean(nanmean(AMOC_SFygtn_ESM_005_LOW(:,:,65:end,4),4),3)./1e6;
      for lat_num = 28:2:160
          if  sum(isnan(AMOC_ESM_005(:,lat_num))==0) >=1
              max_temp  =  find(AMOC_ESM_005(:,lat_num) == max(AMOC_ESM_005(112:140,lat_num)));
              hold on  
              line_max_strf =plot(lat_IAP(lat_num),dens_rag_005(max_temp,1),'-+','MarkerSize',10);
              set(line_max_strf,'color',[.9 .4 .4], 'LineWidth', 2.5);
              clear max_temp
          end
      end
      clear lat_num AMOC_density_max_strf_ESM_20042023 AMOC_ESM_005
      % ################################################################### 
      % ###################################################################
      
      
      xlim([-36 70])
      ylim([26.5 28.3])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',{'60\circS','40\circS','20\circS','0','20\circN','40\circN','60\circN'},'FontSize',20)
      set(gca,'YTick',26.5:0.5:28.5)
      set(gca,'YTickLabel',{'26.5','27','27.5','28','28.5'},'FontSize',20)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0) 
      caxis([-0.8 0.8]);   
      ylabel('                              Neutral density [ kg m^{-3} ]','color','k','fontsize',20) % left y-axis
      xlabel(' Latitude ','color','k','fontsize',20) 
      
      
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
% #########################################################################    
      


% #########################################################################
% #########################################################################
subplot('position',pos{41})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOCyg_V_trend./1e6.*10,1,1),'AlphaData',~isnan(AMOCyg_V_trend));

      % ###################################################################
      % Contours
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',1.5);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',1.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',1.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])   
      % ###################################################################
               
      
      xlim([-36 70])
      ylim([22.5 26.5])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',[],'FontSize',20)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',20)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-0.8 0.8]);   
      title('c. Vertical mixing trend','fontsize',22,'FontWeight','bold')
      
      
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
      
      
subplot('position',pos{42})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOCyg_V_trend./1e6.*10,1,1),'AlphaData',~isnan(AMOCyg_V_trend));

      % ###################################################################
      % Contours  
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',1.5);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(116:end),nanmean(AMOCyg_ESM_005(116:end,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:114),nanmean(AMOCyg_ESM_005(1:114,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',1.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',1.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])   
      % ###################################################################
               

      % ###################################################################
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on
      line_UP_26N_tri  = plot(26,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.9, 0.1, 0.1]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(29.5,28.24, 'RAPID','fontsize',16,'FontWeight','normal'); 
    
      % SAMBA 34.5S 0-6000 m / bottom
      hold on
      line_UP_345S_tri  = plot(-34.5,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.2, 0.7, 0.2], 'MarkerEdgeColor', [0.2, 0.7, 0.2]);
      set(line_UP_345S_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(-31.5,28.24, 'SAMBA','fontsize',16,'FontWeight','normal'); 
      
      % OSNAP 53N 0-6000 m / bottom
      hold on
      line_UP_53N_tri  = plot(53,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.301, 0.745, 0.933]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(56.0,28.24, 'OSNAP','fontsize',16,'FontWeight','normal'); 
      % ###################################################################
      
      
      % ################################################################### 
      % ###################################################################
      % Density with the max stremfunction, 1975-2000 vs 2004-2025, from ISHII data
      AMOC_SFygtn_ESM_005_LOW = AMOC_SFygtn_ESM_005; 
      AMOC_SFygtn_ESM_005_LOW  (AMOC_SFygtn_ESM_005_LOW    ==0) = NaN;
      % 1975-2000
      AMOC_ESM_005 = nanmean(nanmean(AMOC_SFygtn_ESM_005_LOW(:,:,36:61,4),4),3)./1e6;
      for lat_num = 28:2:160
          if  sum(isnan(AMOC_ESM_005(:,lat_num))==0) >=1
              max_temp  =  find(AMOC_ESM_005(:,lat_num) == max(AMOC_ESM_005(112:140,lat_num)));
              hold on  
              line_max_strf =plot(lat_IAP(lat_num),dens_rag_005(max_temp,1),'-+','MarkerSize',9);
              set(line_max_strf,'color',[0, 0.447, 0.741], 'LineWidth', 2.5);
              clear max_temp
          end
      end
      clear lat_num AMOC_density_max_strf_ESM_20042023 AMOC_ESM_005
      
      % 2004-2025
      AMOC_ESM_005 = nanmean(nanmean(AMOC_SFygtn_ESM_005_LOW(:,:,65:end,4),4),3)./1e6;
      for lat_num = 28:2:160
          if  sum(isnan(AMOC_ESM_005(:,lat_num))==0) >=1
              max_temp  =  find(AMOC_ESM_005(:,lat_num) == max(AMOC_ESM_005(112:140,lat_num)));
              hold on  
              line_max_strf =plot(lat_IAP(lat_num),dens_rag_005(max_temp,1),'-+','MarkerSize',10);
              set(line_max_strf,'color',[.9 .4 .4], 'LineWidth', 2.5);
              clear max_temp
          end
      end
      clear lat_num AMOC_density_max_strf_ESM_20042023 AMOC_ESM_005
      % ################################################################### 
      % ###################################################################
      
      
      xlim([-36 70])
      ylim([26.5 28.3])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',{'60\circS','40\circS','20\circS','0','20\circN','40\circN','60\circN'},'FontSize',20)
      set(gca,'YTick',26.5:0.5:28.5)
      set(gca,'YTickLabel',[],'FontSize',20)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-0.8 0.8]);   
      xlabel(' Latitude ','color','k','fontsize',20)      
     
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
% #########################################################################


      

% #########################################################################
% #########################################################################
subplot('position',pos{51})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOCyg_dM_trend./1e6.*10,1,1),'AlphaData',~isnan(AMOCyg_dM_trend));

      % ###################################################################
      % Contours 
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',1.5);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',1.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',1.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])   
      % ###################################################################
               
      
      xlim([-36 70])
      ylim([22.5 26.5])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',[],'FontSize',20)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',[],'FontSize',20)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-0.8 0.8]);   
      title('d. Volume tendency trend','fontsize',22,'FontWeight','bold')

      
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
      
      
subplot('position',pos{52})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOCyg_dM_trend./1e6.*10,1,1),'AlphaData',~isnan(AMOCyg_dM_trend));

      % ###################################################################
      % Contours
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',1.5);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(116:end),nanmean(AMOCyg_ESM_005(116:end,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:114),nanmean(AMOCyg_ESM_005(1:114,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',1.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',1.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])   
      % ###################################################################
               

      % ###################################################################
      % Mark the mooring arrays
      % RAPID 26N 0-6000 m / bottom
      hold on
      line_UP_26N_tri  = plot(26,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.9, 0.1, 0.1]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(29.5,28.24, 'RAPID','fontsize',16,'FontWeight','normal'); 
    
      % SAMBA 34.5S 0-6000 m / bottom
      hold on
      line_UP_345S_tri  = plot(-34.5,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.2, 0.7, 0.2], 'MarkerEdgeColor', [0.2, 0.7, 0.2]);
      set(line_UP_345S_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(-31.5,28.24, 'SAMBA','fontsize',16,'FontWeight','normal'); 
      
      % OSNAP 53N 0-6000 m / bottom
      hold on
      line_UP_53N_tri  = plot(53,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.301, 0.745, 0.933]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(56.0,28.24, 'OSNAP','fontsize',16,'FontWeight','normal'); 
      % ###################################################################
      
      
      % ################################################################### 
      % ###################################################################
      % Density with the max stremfunction, 1975-2000 vs 2004-2025, from ISHII data
      AMOC_SFygtn_ESM_005_LOW = AMOC_SFygtn_ESM_005; 
      AMOC_SFygtn_ESM_005_LOW  (AMOC_SFygtn_ESM_005_LOW    ==0) = NaN;
      % 1975-2000
      AMOC_ESM_005 = nanmean(nanmean(AMOC_SFygtn_ESM_005_LOW(:,:,36:61,4),4),3)./1e6;
      for lat_num = 28:2:160
          if  sum(isnan(AMOC_ESM_005(:,lat_num))==0) >=1
              max_temp  =  find(AMOC_ESM_005(:,lat_num) == max(AMOC_ESM_005(112:140,lat_num)));
              hold on  
              line_max_strf =plot(lat_IAP(lat_num),dens_rag_005(max_temp,1),'-+','MarkerSize',9);
              set(line_max_strf,'color',[0, 0.447, 0.741], 'LineWidth', 2.5);
              clear max_temp
          end
      end
      clear lat_num AMOC_density_max_strf_ESM_20042023 AMOC_ESM_005
      
      % 2004-2025
      AMOC_ESM_005 = nanmean(nanmean(AMOC_SFygtn_ESM_005_LOW(:,:,65:end,4),4),3)./1e6;
      for lat_num = 28:2:160
          if  sum(isnan(AMOC_ESM_005(:,lat_num))==0) >=1
              max_temp  =  find(AMOC_ESM_005(:,lat_num) == max(AMOC_ESM_005(112:140,lat_num)));
              hold on  
              line_max_strf =plot(lat_IAP(lat_num),dens_rag_005(max_temp,1),'-+','MarkerSize',10);
              set(line_max_strf,'color',[.9 .4 .4], 'LineWidth', 2.5);
              clear max_temp
          end
      end
      clear lat_num AMOC_density_max_strf_ESM_20042023 AMOC_ESM_005
      % ################################################################### 
      % ###################################################################
      
      
      xlim([-36 70])
      ylim([26.5 28.3])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',{'60\circS','40\circS','20\circS','0','20\circN','40\circN','60\circN'},'FontSize',20)
      set(gca,'YTick',26.5:0.5:28.5)
      set(gca,'YTickLabel',[],'FontSize',20)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-0.8 0.8]);   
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
      
      hBar21 = colorbar('EastOutside');
      get(hBar21, 'Position') ;
      set(hBar21, 'Position', [ixs+3*ixw+2*ixd+0.010 iys+0.1*iyw+0*iyd 0.012 0.8*iyw+0*iyd]);
      set(hBar21,'ytick',-0.8:0.4:0.8,'yticklabel',{'<-0.8','-0.4','0','0.4','>0.8'},'fontsize',20,'FontName','Arial','LineWidth',1.2,'TickLength',0.058);
      
      ylabel(hBar21, '[ Sv per decade ]','rotation',90,'fontsize',20,'FontName','Arial');
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################    
cd('/Users/**/8_AMOC_Streamfunction/')
% #########################################################################
% #########################################################################


