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
%% FIGURE 4: AMOC-G STREAMFUNCTION CHANGES/TRENDS, R1, NATURE #############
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
% Masking out un-real density 
% Removing the density layer that does not exit
% #########################################################################
% #########################################################################
% ATL BASIN DENSITY [min max] FROM IAPv4.2
% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction_Z_convt/')
load(['cal_AMOC_Z_Streamfunction_V4_ESM_Observations_Z_Convt_2_IAPv42_Annual_Gam_19402023.mat'],...
      'gamma_lat_minmax_ann','dep_IAP','lon_IAP','lat_IAP','time_ann')
% #########################################################################
    % #########################################################################
    AMOC_Air_trend  (AMOC_Air_trend==0) = NaN;
    for lat_num = 1:size(AMOC_Air_trend,2)
        AMOCyg_lat   = squeeze(AMOC_Air_trend(:,lat_num));
        % min density at each latitude
        AMOCyg_lat(dens_rag_005 < min(squeeze(gamma_lat_minmax_ann(lat_num,1,65:84))))=NaN;
        % max density at each latitude
        AMOCyg_lat(dens_rag_005 > max(squeeze(gamma_lat_minmax_ann(lat_num,2,65:84))))=NaN;
        AMOC_Air_trend(:,lat_num) = AMOCyg_lat;
        clear AMOCyg_lat
    end
    % #########################################################################

    % #########################################################################
    AMOC_Ocn_trend  (AMOC_Ocn_trend==0) = NaN;
    for lat_num = 1:size(AMOC_Ocn_trend,2)
        AMOCyg_lat   = squeeze(AMOC_Ocn_trend(:,lat_num));
        % min density at each latitude
        AMOCyg_lat(dens_rag_005 < min(squeeze(gamma_lat_minmax_ann(lat_num,1,65:84))))=NaN;
        % max density at each latitude
        AMOCyg_lat(dens_rag_005 > max(squeeze(gamma_lat_minmax_ann(lat_num,2,65:84))))=NaN;
        AMOC_Ocn_trend(:,lat_num) = AMOCyg_lat;
        clear AMOCyg_lat
    end
    % #########################################################################

    % #########################################################################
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
% #########################################################################


% #########################################################################
% #########################################################################
% 13. Strtification dT/dz, and dS/dz Changes - IAPv4.2.2, EN4-ESM, Ishii
cd('/Users/**/6_WMT_by_Mixing_Stratification_TS_Changes/')
time_ann = (1975 : 2025)';
% #########################################################################
% 1. IAPv4.2
load(['cal_TS_Stratification_dTSdZ_R1_Nature_2_IAPv422_TSG_1500m_Ann_19752025.mat'],...
      'gamma_ATL_ann','CT_ATL_ann','SA_ATL_ann','dep_IAP','lon_IAP','lat_IAP','time_ann')

    gamma_ATL_clim(:,:,1) = squeeze(nanmean(nanmean(gamma_ATL_ann(:,:,1:11,30:end),4),3));
    SA_ATL_ann_100m(:,:,:)= squeeze(nanmean(SA_ATL_ann(:,:,1:11,:),3));
    dCT_ATL_ann (:,:,:,1) = squeeze((CT_ATL_ann(:,:,1,:) - CT_ATL_ann(:,:,11,:))./100);
    dSA_ATL_ann (:,:,:,1) = squeeze((SA_ATL_ann(:,:,1,:) - SA_ATL_ann(:,:,11,:))./100);
    dGA_ATL_ann (:,:,:,1) = squeeze(nanmean(gamma_ATL_ann(:,:,11:40,:),3) - nanmean(gamma_ATL_ann(:,:,1:5,:),3));
    clear CT_ATL_ann gamma_ATL_ann SA_ATL_ann
% #########################################################################

% #########################################################################
% 2. Ishii
load(['cal_TS_Stratification_dTSdZ_R1_Nature_3_ISHII_TSG_1500m_Ann_19752025.mat'],...
      'gamma_ATL_ann','CT_ATL_ann','SA_ATL_ann','dep_Ishii','lon_Ishii','lat_Ishii','time_ann')

    gamma_ATL_clim(:, 1:180,  2) = squeeze(nanmean(nanmean(gamma_ATL_ann(:,:,1:11,30:end),4),3)); 
    SA_ATL_ann_100m(:,1:180,:,2) = squeeze(nanmean(SA_ATL_ann(:,:,1:11,:),3));
    dCT_ATL_ann   (:, 1:180,:,2) = squeeze((CT_ATL_ann(:,:,1,:) - CT_ATL_ann(:,:,11,:))./100);
    dSA_ATL_ann   (:, 1:180,:,2) = squeeze((SA_ATL_ann(:,:,1,:) - SA_ATL_ann(:,:,11,:))./100);
    dGA_ATL_ann   (:, 1:180,:,2) = squeeze(nanmean(gamma_ATL_ann(:,:,11:40,:),3) - nanmean(gamma_ATL_ann(:,:,1:5,:),3));
    clear CT_ATL_ann gamma_ATL_ann SA_ATL_ann
% #########################################################################
     
% #########################################################################
% 3. EN4-ESM
load(['cal_TS_Stratification_dTSdZ_R1_Nature_4_EN4_TSG_1500m_Ann_19752025.mat'],...
      'gamma_ATL_ann','CT_ATL_ann','SA_ATL_ann','depth10','lon_EN4','lat_EN4','time_ann')

    gamma_ATL_clim(:, 8:180,     3) = squeeze(nanmean(nanmean(gamma_ATL_ann(:,:,1:11,30:end),4),3)); 
    SA_ATL_ann_100m(:,8:180,:,3) = squeeze(nanmean(SA_ATL_ann(:,:,1:11,:),3));
    dCT_ATL_ann   (:, 8:180,:,3) = squeeze((CT_ATL_ann(:,:,1,:) - CT_ATL_ann(:,:,11,:))./100);   
    dSA_ATL_ann   (:, 8:180,:,3) = squeeze((SA_ATL_ann(:,:,1,:) - SA_ATL_ann(:,:,11,:))./100);
    dGA_ATL_ann   (:, 8:180,:,3) = squeeze(nanmean(gamma_ATL_ann(:,:,11:40,:),3) - nanmean(gamma_ATL_ann(:,:,1:5,:),3));
    clear CT_ATL_ann gamma_ATL_ann SA_ATL_ann
% #########################################################################

% #########################################################################
gamma_ATL_clim(gamma_ATL_clim  ==0) = NaN;
SA_ATL_ann_100m(SA_ATL_ann_100m==0) = NaN;
dCT_ATL_ann   (dCT_ATL_ann     ==0) = NaN;
dSA_ATL_ann   (dSA_ATL_ann     ==0) = NaN;
dGA_ATL_ann   (dGA_ATL_ann     ==0) = NaN;

% ESM
gamma_ATL_clim = nanmean(gamma_ATL_clim,3);
SA_ATL_ann_100m= nanmean(SA_ATL_ann_100m,4);
dCT_ATL_ann    = nanmean(dCT_ATL_ann,   4);
dSA_ATL_ann    = nanmean(dSA_ATL_ann,   4);
dGA_ATL_ann    = nanmean(dGA_ATL_ann,   4);
% #########################################################################
% #########################################################################
% Linear Trend from 1975 to 2025
time_ann_idx = time_ann >= 1975;
for i=1:size(dCT_ATL_ann,1)
    disp(['dTS_dZ trend# dens#',num2str(i),' #ESM'])
    for j=1:size(dCT_ATL_ann,2)
        % 1975-2025
        p1 = polyfit(time_ann(time_ann_idx), squeeze(dGA_ATL_ann(i,j,time_ann_idx)),1);
        dGA_ATL_trend(i,j)=p1(1);
        clear p1
    end
end
clear i j time mld0
cd('/Users/**/8_AMOC_Streamfunction/')
% #########################################################################
% #########################################################################
 

% #########################################################################
% #########################################################################
% 4. AMOC Thickness from IAPv42, 1975-2025, lighter than 27.5 or 27.6
   cd('/Users/**/5_AMOC_Thickness_AAIW_LSW_NADW/')
   disp([ 'AMOC Thickness #IAPv4.2 27.5 / 27.6'])
   load(['cal_plot_AMOC_Thickness_AAIW_LSW_NADW_Trend_R1_Nature_19752025_IAPv422_AAIW_Thickness.mat'],...
         'thick_AAIW273','thick_AAIW275','thick_AAIW276','thick_NADW273','thick_NADW275','thick_NADW276',...
         'dep_IAP','AMOC_idx_mon','lon_IAP','lat_IAP','time_ann')
   thick_AAIW273(thick_AAIW273==0)=NaN;
   thick_AAIW275(thick_AAIW275==0)=NaN;
   thick_AAIW276(thick_AAIW276==0)=NaN;
   thick_NADW273(thick_NADW273==0)=NaN;
   thick_NADW275(thick_NADW275==0)=NaN;
   thick_NADW276(thick_NADW276==0)=NaN;
   
   thick_AAIW273_ESM = thick_AAIW273;
   thick_AAIW275_ESM = thick_AAIW275;
   thick_AAIW276_ESM = thick_AAIW276;
   thick_NADW273_ESM = thick_NADW273;
   thick_NADW275_ESM = thick_NADW275;
   thick_NADW276_ESM = thick_NADW276;
   clear thick_AAIW276 thick_AAIW275 thick_AAIW273 thick_NADW273 thick_NADW275 thick_NADW276
% #########################################################################
 
% #########################################################################
% ESM Climatology and Trends
   thick_AAIW273_ESM(thick_AAIW273_ESM==0) = NaN;
   thick_AAIW275_ESM(thick_AAIW275_ESM==0) = NaN;
   thick_AAIW276_ESM(thick_AAIW276_ESM==0) = NaN;
   thick_NADW273_ESM(thick_NADW273_ESM==0) = NaN;
   thick_NADW275_ESM(thick_NADW275_ESM==0) = NaN;
   thick_NADW276_ESM(thick_NADW276_ESM==0) = NaN;
   
   thick_AAIW273_ESM_clim = nanmean(nanmean(thick_AAIW273_ESM(:,:,:,1),4),3);
   thick_AAIW275_ESM_clim = nanmean(nanmean(thick_AAIW275_ESM(:,:,:,1),4),3);
   thick_AAIW276_ESM_clim = nanmean(nanmean(thick_AAIW276_ESM(:,:,:,1),4),3);
   
   thick_NADW273_ESM_clim = nanmean(nanmean(thick_NADW273_ESM(:,:,:,1),4),3);
   thick_NADW275_ESM_clim = nanmean(nanmean(thick_NADW275_ESM(:,:,:,1),4),3);
   thick_NADW276_ESM_clim = nanmean(nanmean(thick_NADW276_ESM(:,:,:,1),4),3);
   
   % 1975-2025
   % Linear Trend from 1975 to 2025
   time_ann = (1975 : 2025)';
   time_ann_idx = time_ann >= 1975;
   for data_num = 1
       for i = 1:size(thick_AAIW275_ESM,1)
           disp(['AAIW thickness trend# lon#',num2str(i),' Data#',num2str(data_num)])
           for j = 1:size(thick_AAIW275_ESM,2)
                p1 = polyfit(time_ann(time_ann_idx),squeeze(nanmean(thick_AAIW273_ESM(i,j,time_ann_idx,data_num),4)),1);
                thick_AAIW273_ESM_trend(i,j,data_num) = p1(1);
                clear p1
                p1 = polyfit(time_ann(time_ann_idx),squeeze(nanmean(thick_AAIW275_ESM(i,j,time_ann_idx,data_num),4)),1);
                thick_AAIW275_ESM_trend(i,j,data_num) = p1(1);
                clear p1
                p1 = polyfit(time_ann(time_ann_idx),squeeze(nanmean(thick_AAIW276_ESM(i,j,time_ann_idx,data_num),4)),1);
                thick_AAIW276_ESM_trend(i,j,data_num) = p1(1);
                clear p1
                p1 = polyfit(time_ann(time_ann_idx),squeeze(nanmean(thick_NADW273_ESM(i,j,time_ann_idx,data_num),4)),1);
                thick_NADW273_ESM_trend(i,j,data_num) = p1(1);
                clear p1
                p1 = polyfit(time_ann(time_ann_idx),squeeze(nanmean(thick_NADW275_ESM(i,j,time_ann_idx,data_num),4)),1);
                thick_NADW275_ESM_trend(i,j,data_num) = p1(1);
                clear p1
                p1 = polyfit(time_ann(time_ann_idx),squeeze(nanmean(thick_NADW276_ESM(i,j,time_ann_idx,data_num),4)),1);
                thick_NADW276_ESM_trend(i,j,data_num) = p1(1);
                clear p1
           end
       end
   end
   clear i j data_num
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################
   figure('Color',[1 1 1]);  %create a new figure of white color background

   ixs = 0.04; ixe = 0.02;  ixd = 0.055; ixw = (1-ixs-ixe-2*ixd)/3;
   iys = 0.10; iye = 0.10;  iyd = 0.060; iyw = (1-iys-iye-1*iyd)/2;

   pos{11}    = [ixs+0*ixw+0*ixd     iys+0*iyw+0*iyd     ixw      2.0*iyw+1*iyd]; 
   
   pos{1211}  = [ixs+1*ixw+1.05*ixd   iys+1.6*iyw+1*iyd   0.86*ixw 0.4*iyw];
   pos{1212}  = [ixs+1*ixw+1.05*ixd   iys+1.0*iyw+1*iyd   0.86*ixw 0.6*iyw];
   
   pos{1221}  = [ixs+1*ixw+1.05*ixd   iys+0.6*iyw+0*iyd   0.86*ixw 0.4*iyw];
   pos{1222}  = [ixs+1*ixw+1.05*ixd   iys+0.0*iyw+0*iyd   0.86*ixw 0.6*iyw];
   
   pos{131}   = [ixs+1.91*ixw+2*ixd  iys+1.0*iyw+1*iyd   1.10*ixw 0.9*iyw]; 
   pos{132}   = [ixs+1.91*ixw+2*ixd  iys+0.0*iyw+0*iyd   1.10*ixw 0.9*iyw];
% ######################################################################### 
    clear color color0 
    color0=cbrewer('div', 'RdBu', 40,'pchip');
    color0=color0(size(color0,1):-1:1,:);
% #########################################################################


% #########################################################################
% #########################################################################
% 1. AMOC Upper Limb Strength by Latitude 
% #########################################################################
subplot('position',pos{11})
    % #####################################################################
    % RAPID At 26N
    line_LAT_ESM_26N  = plot(26.5,nanmean(amoc_sigma_mon_corr(:),1),'^','MarkerSize',25,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerFaceColor', [0.494, 0.184, 0.556]); 
    % #####################################################################
          

    % #####################################################################
    % #####################################################################
    % Uncertainty Range
    % Climatology strength during 1975-2000
    AMOC_time_upper_005_clim      = squeeze(nanmean(AMOC_time_upper_005(:,36:61,2:5),2));
    % Standard deviation
        for lat_num = 1:length(lat_IAP)
            hold on

            AMOC_time(:,1)    = squeeze(AMOC_time_upper_005_clim(lat_num,:))';
            bar_std_ESM       = std(AMOC_time(:,1),1,'omitnan');
            clear               AMOC_time

            bar_LAT_ESM_7500  = errorbar(lat_IAP(lat_num),nanmean(AMOC_time_upper_005_clim(lat_num,:),2), bar_std_ESM); clear bar_std_ESM
            set(bar_LAT_ESM_7500,'color',[.6 .6 .6],'LineWidth',1.5,'linestyle','-');
        end
        clear lat_num 
        
        
    % Climatology strength during 2004-2025
    AMOC_time_upper_005_clim      = squeeze(nanmean(AMOC_time_upper_005(:,65:end,2:5),2));
    % Standard deviation
        for lat_num = 1:length(lat_IAP)
            hold on

            AMOC_time(:,1)    = squeeze(AMOC_time_upper_005_clim(lat_num,:))';
            bar_std_ESM       = std(AMOC_time(:,1),1,'omitnan');
            clear               AMOC_time

            bar_LAT_ESM_0423  = errorbar(lat_IAP(lat_num),nanmean(AMOC_time_upper_005_clim(lat_num,:),2), bar_std_ESM); clear bar_std_ESM
            set(bar_LAT_ESM_0423,'color',[.1 .1 .1],'LineWidth',1.5,'linestyle','-');
        end
        clear lat_num 
    % #####################################################################
    % #####################################################################  
        
    
    
    % #####################################################################
    % #####################################################################
    % Mean AMOC upper limb strength decomposition
    % Climatology strength during 1975-2000
    % Air-Sea
    hold on
    AMOC_time_upper_005_clim_F    = squeeze(nanmean(nanmean(AMOC_time_upper_005_F(:,36:61,2:5),3),2));
    line_LAT_ESM_7500_F           = plot(lat_IAP,AMOC_time_upper_005_clim_F);    
    set(line_LAT_ESM_7500_F,'color',[.7, 0.3, 0.9],'LineWidth',3.5,'linestyle','--');
    hold on
    AMOC_time_upper_005_clim_F    = squeeze(nanmean(nanmean(AMOC_time_upper_005_F(:,65:end,2:5),3),2));
    line_LAT_ESM_0423_F           = plot(lat_IAP,AMOC_time_upper_005_clim_F);    
    set(line_LAT_ESM_0423_F,'color',[.7, 0.3, 0.9],'LineWidth',4.0,'linestyle','-');
    
    % dM/dt
    hold on
    AMOC_time_upper_005_clim_dM  = squeeze(nanmean(nanmean(AMOC_time_upper_005_dM(:,36:61,2:5),3),2));
    line_LAT_ESM_7500_dM         = plot(lat_IAP,AMOC_time_upper_005_clim_dM);    
    set(line_LAT_ESM_7500_dM,'color',[0.2, 0.6, 0.8],'LineWidth',3.5,'linestyle','--');
    hold on
    AMOC_time_upper_005_clim_dM  = squeeze(nanmean(nanmean(AMOC_time_upper_005_dM(:,65:end,2:5),3),2));
    line_LAT_ESM_0423_dM         = plot(lat_IAP,AMOC_time_upper_005_clim_dM);        
    set(line_LAT_ESM_0423_dM,'color',[0.2, 0.6, 0.8],'LineWidth',4.0,'linestyle','-');
    
    % V
    hold on
    AMOC_time_upper_005_clim_V  = squeeze(nanmean(nanmean(AMOC_time_upper_005_V(:,36:61,2:5),3),2)) + squeeze(nanmean(nanmean(AMOC_time_upper_005_N(:,36:61,2:5),3),2));
    line_LAT_ESM_7500_V         = plot(lat_IAP,AMOC_time_upper_005_clim_V);    
    set(line_LAT_ESM_7500_V,'color',[0.8, 0.3, 0.3],'LineWidth',3.5,'linestyle','--');
    hold on
    AMOC_time_upper_005_clim_V  = squeeze(nanmean(nanmean(AMOC_time_upper_005_V(:,65:end,2:5),3),2)) + squeeze(nanmean(nanmean(AMOC_time_upper_005_N(:,65:end,2:5),3),2));
    line_LAT_ESM_0423_V         = plot(lat_IAP,AMOC_time_upper_005_clim_V);        
    set(line_LAT_ESM_0423_V,'color',[0.8, 0.3, 0.3],'LineWidth',4.0,'linestyle','-');
    % #####################################################################
    % #####################################################################
    
    
    
    % #####################################################################
    % #####################################################################
    % Climatology strength during 1980-2000
    AMOC_time_upper_005_clim      = squeeze(nanmean(AMOC_time_upper_005(:,36:61,2:5),2));
    % Ensemble mean 
    for lat_num = 1:length(lat_IAP)
        hold on
        line_LAT_ESM_7500 = plot(lat_IAP(lat_num)-0.5: lat_IAP(lat_num)+0.5,nanmean(AMOC_time_upper_005_clim(lat_num,:),2).*ones(length(lat_IAP(lat_num)-0.5: lat_IAP(lat_num)+0.5),1));    
        set(line_LAT_ESM_7500,'color',[0    , 0.447, 0.741],'LineWidth',16.0,'linestyle','-');
    end
    clear lat_num AMOC_time_upper_005_clim
    
    
    % Climatology strength during 2004-2025
    AMOC_time_upper_005_clim      = squeeze(nanmean(AMOC_time_upper_005(:,65:end,2:5),2));
    % Ensemble mean 
    for lat_num = 1:length(lat_IAP)
        hold on
        line_LAT_ESM_0423 = plot(lat_IAP(lat_num)-0.5: lat_IAP(lat_num)+0.5,nanmean(AMOC_time_upper_005_clim(lat_num,:),2).*ones(length(lat_IAP(lat_num)-0.5: lat_IAP(lat_num)+0.5),1));    
        set(line_LAT_ESM_0423,'color',[0.9, 0.4, 0.4],'LineWidth',14.0,'linestyle','-');
    end
    clear lat_num AMOC_time_upper_005_clim
    % #####################################################################
    % #####################################################################
    
    
    % #####################################################################
    % RAPID At 26N
    line_LAT_ESM_26N  = plot(26.5,nanmean(amoc_sigma_mon_corr(:),1),'^','MarkerSize',25,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.1, 0.1, 0.1]); 
    % #####################################################################
        
    
    % #####################################################################
    % OSNAP AMOC
    cd('/Users/**/9_AMOC_53N_OSNAP/')
    MOC_OSNAP_Mon  = ncread('OSNAP_MOC_MHT_MFT_TimeSeries_201408_202207_2025.nc','MOC_ALL');
    hold on
    line_LAT_ESM_53N  = plot(53,nanmean(MOC_OSNAP_Mon(:),1),'^','MarkerSize',25,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.1, 0.1, 0.1]);    
    % #####################################################################

    
    % #####################################################################
    % SAMBA SAMOC % Kersale et al. (2020): The time-mean meridional volume transport from September 2013 to July 2017 is 17.3 ± 5.0 sverdrup (Sv) northward in the upper cell (time mean ± bias; 1 Sv = 10 6 m3 s?
    hold on
    line_LAT_ESM_34S  = plot(-34.5,17.3,'^','MarkerSize',25,'MarkerFaceColor', [0.2, 0.7, 0.2], 'MarkerEdgeColor', [0.1, 0.1, 0.1]);    
    % #####################################################################
    
  
    % #####################################################################    
    leg=legend([line_LAT_ESM_7500 line_LAT_ESM_0423 line_LAT_ESM_7500_F line_LAT_ESM_0423_F line_LAT_ESM_7500_V line_LAT_ESM_0423_V line_LAT_ESM_7500_dM line_LAT_ESM_0423_dM line_LAT_ESM_34S line_LAT_ESM_26N line_LAT_ESM_53N],...
                  'AMOC, 1975-2000',...
                  'AMOC, 2004-2025',...
                  'Air-sea, 1975-2000',...
                  'Air-Sea, 2004-2025',...
                  'Mixing, 1975-2000',...
                  'Mixing, 2004-2025',...
                  'Vol. tend., 1975-2000',...
                  'Vol. tend., 2004-2025',...
                  'SAMBA, 2013-2017',...
                  'RAPID, 2004-2024',...
                  'OSNAP, 2014-2022',...
                  'Location','southwest','fontsize',16,'Orientation','vertical','NumColumns',2); %line_IW_IAPv4 'AMOC-upper limb, IAPv4',...
    set(leg,'fontsize',16)
    hold on
    legend('boxoff')
    % #####################################################################

      
    xlim([-35 60])
    set(gca,'XTick',-30:15:60)
    set(gca,'XTickLabel',{'30\circS','15\circS','0','15\circN','30\circN','45\circN','60\circN'},'FontSize',20)
    ylim([-6.5 25.0])
    set(gca,'YTick',0:5:25)
    set(gca,'YTickLabel',{'0','5','10','15','20','25'},'FontSize',20)
    set(gca,'tickdir','in','box','on')
    grid off
    set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')

    ylabel('[ Sv ]','color','k','fontsize',20) % left y-axis
    xlabel(' Latitude ','color','k','fontsize',20) 
    title('a. AMOC strength across latitudes','fontsize',22,'FontWeight','bold')
% #########################################################################
% #########################################################################





% #########################################################################
% #########################################################################
subplot('position',pos{1211})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOC_Air_trend./1e6,2,1),...
                                             'AlphaData',~isnan(AMOC_Air_trend));
                                         
      % ###################################################################
      % Contours
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])      
      % ###################################################################
      
      xlim([-35 68])
      ylim([22.5 26.5])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',[],'FontSize',19)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',{'21','22','23','24','25','26','27','28'},'FontSize',19)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-0.12 0.12]);  
      title('b. Air-sea flux term trend','fontsize',22,'FontWeight','bold')
      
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
      
      
      
subplot('position',pos{1212})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOC_Air_trend./1e6,2,1),...
                                             'AlphaData',~isnan(AMOC_Air_trend));
                                         
      % ###################################################################
      % Contours
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(116:end),nanmean(AMOCyg_ESM_005(116:end,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:114),nanmean(AMOCyg_ESM_005(1:114,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])   
      % ###################################################################
          

      % ###################################################################
      % Subtropical Cell: MW
      dens_rag_01 = (21.1:0.1:28.9)';
      % 26N
      hold on
      line_UP_26N_tri  = plot(26,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.9, 0.1, 0.1]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(29.5,28.23, 'RAPID','fontsize',14,'FontWeight','normal'); 
    
      % 34.5S
      hold on
      line_UP_345S_tri  = plot(-34.5,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.2, 0.7, 0.2], 'MarkerEdgeColor', [0.2, 0.7, 0.2]);
      set(line_UP_345S_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(-31.5,28.23, 'SAMBA','fontsize',14,'FontWeight','normal'); 
      
      % 53N
      hold on
      line_UP_53N_tri  = plot(53,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.301, 0.745, 0.933]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(56.0,28.23, 'OSNAP','fontsize',14,'FontWeight','normal'); 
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
      
      
      xlim([-35 68])
      ylim([26.5 28.3])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',[],'FontSize',19)
      set(gca,'YTick',26.5:0.5:28.5)
      set(gca,'YTickLabel',{'26.5','27','27.5','28','28.5'},'FontSize',19)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-0.12 0.12]); 
      
      ylabel('                              Neutral density [ kg m^{-3} ]','color','k','fontsize',19) % left y-axis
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
subplot('position',pos{1221})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOC_Ocn_trend./1e6,2,1),...
                                             'AlphaData',~isnan(AMOC_Ocn_trend));
                                         
      % ###################################################################
      % Contours
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])   
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])   
      % ###################################################################
               
      
      xlim([-35 68])
      ylim([22.5 26.5])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',[],'FontSize',19)
      set(gca,'YTick',21:1:28.5)
      set(gca,'YTickLabel',{'21','22','23','24','25','26','27','28'},'FontSize',19)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-0.12 0.12]); 
      title('c. Mixing and volume term trend','fontsize',22,'FontWeight','bold')
      
      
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
      
      
subplot('position',pos{1222})
      imagesc(lat_IAP,dens_rag(1:end),smooth2a(AMOC_Ocn_trend./1e6,2,1),...
                                             'AlphaData',~isnan(AMOC_Ocn_trend));

      % ###################################################################
      % Contours
      hold on 
      [C012,h012]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[-2 -2],'k-');
      set(h012,'color',[.2 .4 .6],'linewidth',2.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',300,'fontsize',14,'color',[.2 .2 .2])   
      
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(116:end),nanmean(AMOCyg_ESM_005(116:end,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[.8 .3 .3],'linewidth',2.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C02,h02]=contour(lat_IAP,dens_rag_005(1:114),nanmean(AMOCyg_ESM_005(1:114,:,2:5),3)./1e6,[9 9],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.5);
      v02 = 9;
      clabel(C02,h02,v02,'labelspacing',500,'fontsize',14,'color',[.2 .2 .2])  
      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,2:5),3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',800,'fontsize',14,'color',[.2 .2 .2])   
      % ###################################################################
               

      % ###################################################################
      % Subtropical Cell: MW
      dens_rag_01 = (21.1:0.1:28.9)';
      % 26N
      hold on
      line_UP_26N_tri  = plot(26,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.9, 0.1, 0.1]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(29.5,28.23, 'RAPID','fontsize',14,'FontWeight','normal'); 
    
      % 34.5S
      hold on
      line_UP_345S_tri  = plot(-34.5,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.2, 0.7, 0.2], 'MarkerEdgeColor', [0.2, 0.7, 0.2]);
      set(line_UP_345S_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(-31.5,28.23, 'SAMBA','fontsize',14,'FontWeight','normal'); 
      
      % 53N
      hold on
      line_UP_53N_tri  = plot(53,28.3,'^','MarkerSize',16,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.301, 0.745, 0.933]);
      set(line_UP_26N_tri,'color',[0.1, 0.1, 0.1], 'LineWidth', 1.5);
      text(56.0,28.23, 'OSNAP','fontsize',14,'FontWeight','normal'); 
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
      
      xlim([-35 68])
      ylim([26.5 28.3])
      set(gca,'XTick',-60:20:60)
      set(gca,'XTickLabel',{'60\circS','40\circS','20\circS','0','20\circN','40\circN','60\circN'},'FontSize',19)
      set(gca,'YTick',26.5:0.5:28.5)
      set(gca,'YTickLabel',{'26.5','27','27.5','28','28.5'},'FontSize',19)
      set(gca,'tickdir','in','box','on')
      grid off
      set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
      colormap(gca,color0)
      caxis([-0.12 0.12]); 
      ylabel('                              Neutral density [ kg m^{-3} ]','color','k','fontsize',20) % left y-axis
      xlabel(' Latitude ','color','k','fontsize',19)      
     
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

  hBar21 = colorbar('EastOutside');
  get(hBar21, 'Position') ;
  set(hBar21, 'Position', [ixs+1.86*ixw+1.05*ixd+0.005 iys+0.65*iyw+0*iyd 0.010 0.7*iyw+1*iyd]);
  set(hBar21,'ytick',-0.12:0.06:0.12,'yticklabel',{'<-1.2','-0.6','0','0.6','>1.2'},'fontsize',19,'FontName','Arial','LineWidth',1.2,'TickLength',0.05);
  text(69,26.55,'Sv/decade','fontsize',18,'FontName','Arial');
% #########################################################################
% #########################################################################



% #########################################################################
% #########################################################################
% 3. PLOTTING Strtification dG/dZ and AMOC upper-limb thickness
% #########################################################################
   ixs = 0.04; ixe = 0.027;  ixd = 0.055; ixw = (1-ixs-ixe-2*ixd)/3;
   iys = 0.10; iye = 0.100;  iyd = 0.060; iyw = (1-iys-iye-1*iyd)/2;

   pos{11}   = [ixs+0*ixw+0*ixd  iys+0*iyw+0*iyd   ixw 2.0*iyw+1*iyd]; 
   
   pos{1211}  = [ixs+1*ixw+1.1*ixd  iys+1.6*iyw+1*iyd   0.85*ixw 0.4*iyw];
   pos{1212}  = [ixs+1*ixw+1.1*ixd  iys+1.0*iyw+1*iyd   0.85*ixw 0.6*iyw];
   
   pos{1221}  = [ixs+1*ixw+1.1*ixd  iys+0.6*iyw+0*iyd   0.85*ixw 0.4*iyw];
   pos{1222}  = [ixs+1*ixw+1.1*ixd  iys+0.0*iyw+0*iyd   0.85*ixw 0.6*iyw];
   
   pos{131}  = [ixs+2.0*ixw+2*ixd  iys+1.0*iyw+1*iyd  0.86*ixw 1*iyw]; 
   pos{132}  = [ixs+2.0*ixw+2*ixd  iys+0.0*iyw+0*iyd  0.86*ixw 1*iyw];      

        % #################################################################
        clear color color0 
        color=cbrewer('seq', 'Blues', 20,'pchip');
        color0( 1:18,:) = color(18:-1:1,:);

        color=cbrewer('seq', 'OrRd', 20,'pchip');
        color0(19:36,:) = color(1:1:18,:);
        % ################################################################# 
      
% #########################################################################
subplot('position',pos{131})
        m_proj('miller','lon',[-79 14],'lat',[30 72]);    
    
        m_pcolor(lon_IAP,lat_IAP,dGA_ATL_trend'.*10);
        shading flat
        
        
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
            m_plot([loc_osnap_lon(i) loc_osnap_lon(i+1)],[loc_osnap_lat(i) loc_osnap_lat(i+1)], 'color',[0    , 0.447, 0.741], 'linewidth',5.0, 'linestyle','-');
        end
        clear i loc_osnap_lon loc_osnap_lat
        m_text(-30, 56, 'OSNAP','FontSize',18,'FontWeight','normal','color',[0.301, 0.745, 0.833])
        % #################################################################
        
        
        % #################################################################
        % Mask for Gulf Stream
        % ###############################################################
          % Boundary Current Mask:
          disp('Basin Mask#')
          gulfstm     = ncread('ocean_basins_and_dynamical_masks_Martínez-Moreno2021NCC.nc','boundarycurrents_processes_mask');
          gulfstm_lon = ncread('ocean_basins_and_dynamical_masks_Martínez-Moreno2021NCC.nc','lon');
          gulfstm_lat = ncread('ocean_basins_and_dynamical_masks_Martínez-Moreno2021NCC.nc','lat');

          gulfstm0(  1:180,:) = gulfstm(181:360,:);
          gulfstm0(181:360,:) = gulfstm(  1:180,:);
          gulfstm             = gulfstm0;          clear gulfstm0
          % ###############################################################
        
        hold on
        gulfstm(isnan(gulfstm)) = 0;
        [CGS,hGS] = m_contour(lon_IAP,lat_IAP,gulfstm',[0.5 0.5],'color',[0.2, 0.6, 0.2],'linewidth',3.0);
        vGS       = [];
        clabel(CGS,hGS,vGS,'labelspacing', 1000,'fontsize',16,'color',[.2 .4 .8])
        m_text(-67, 38, 'Gulf Stream','FontSize',17,'FontWeight','normal','color',[0.2, 0.6, 0.2])
        % #################################################################
        
        
        % #################################################################
        % Upper 55m Neutral Density                 #######################
        hold on
        [C123,h123]= m_contour(lon_IAP,lat_IAP,gamma_ATL_clim',[26.6 26.6],'color',[0.5, 0.5, 0.5],'linewidth',2.0);
        v123=26.5;
        clabel(C123,h123,v123,'labelspacing', 1000,'fontsize',16,'color',[.2 .2 .2])
        hold on
        [C14,h14]  = m_contour(lon_IAP,lat_IAP,gamma_ATL_clim',[27.3 27.3],'color',[0.4, 0.4, 0.4],'linewidth',2.0);
        v14=27.2;
        clabel(C14,h14,v14,   'labelspacing', 1000,'fontsize',16,'color',[.2 .2 .2])
        hold on
        [C15,h15]  = m_contour(lon_IAP,lat_IAP,gamma_ATL_clim',[27.6 27.6],'color',[0.3, 0.3, 0.3],'linewidth',2.0);
        v15=27.6;
        clabel(C15,h15,v15,   'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])
        % #################################################################
        
        
        hold on
        m_grid('box','on','tickdir','in','linestyle','none','LineWidth',1.5,'ticklen',0.01,'fontsize',19,...
                    'xticklabels',[],'xaxislocation','bottom','xtick',[-180:20:180],'Rotation',0,...
                    'yaxislocation','left','ytick',[-80:10:80]);
        m_coast('patch',[0.6 0.6 0.6],'edgecolor',[0.4 0.4 0.4]); 

        hold on;
        clear color color0 
        color=cbrewer('div', 'RdBu', 48,'pchip');
        color0(1:40,:) = color(size(color,1):-1:9,:);
        clear color
        color=cbrewer('div', 'RdBu', 60,'pchip');
        color0(21:40,:) = color(30:-1:11,:);
        colormap(gca,color0)
        caxis([-0.040 0.040]);
        
        title('d. Trend of stratification','fontsize',22,'FontWeight','bold')
        grid on
        
        hBar31 = colorbar('EastOutside');
        get(hBar31, 'Position') ;
        set(hBar31, 'Position', [ixs+2.86*ixw+2*ixd++0.006 iys+1.2*iyw+1*iyd 0.008 0.6*iyw]);
        set(hBar31,'ytick',-0.04:0.02:0.04,'yticklabel',{'<-4','-2','0','2','>4'},'fontsize',19,'FontName','Arial','LineWidth',1.2,'TickLength',0.057);
        ylabel(hBar31, '[ 10^{-2} kg m^{-3} per decade]','rotation',90,'fontsize',19);
        % #################################################################
        
        
% #########################################################################
subplot('position',pos{132})
        m_proj('miller','lon',[-79 14],'lat',[30 72]);     
        
        % #################################################################
        thick_AAIW_trend = thick_AAIW276_ESM_trend;
        thick_NADW_trend = thick_NADW275_ESM_trend;

        m_pcolor(lon_IAP,lat_IAP,smooth2a(nanmean(thick_AAIW_trend(:,:,:),3)',1,1));
        shading flat
        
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
            m_plot([loc_osnap_lon(i) loc_osnap_lon(i+1)],[loc_osnap_lat(i) loc_osnap_lat(i+1)], 'color',[0    , 0.447, 0.741], 'linewidth',5.0, 'linestyle','-');
        end
        clear i loc_osnap_lon loc_osnap_lat
        % #################################################################
        
        
        % #################################################################
        % Mask for Gulf Stream
        % ###############################################################
          % Boundary Current Mask:
          disp('Basin Mask#')
          gulfstm     = ncread('ocean_basins_and_dynamical_masks_Martínez-Moreno2021NCC.nc','boundarycurrents_processes_mask');
          gulfstm_lon = ncread('ocean_basins_and_dynamical_masks_Martínez-Moreno2021NCC.nc','lon');
          gulfstm_lat = ncread('ocean_basins_and_dynamical_masks_Martínez-Moreno2021NCC.nc','lat');

          gulfstm0(  1:180,:) = gulfstm(181:360,:);
          gulfstm0(181:360,:) = gulfstm(  1:180,:);
          gulfstm             = gulfstm0;          clear gulfstm0
          % ###############################################################
        
        hold on
        gulfstm(isnan(gulfstm)) = 0;
        [CGS,hGS] = m_contour(lon_IAP,lat_IAP,gulfstm',[0.5 0.5],'color',[0.2, 0.6, 0.2],'linewidth',3.0);
        vGS       = [];
        clabel(CGS,hGS,vGS,'labelspacing', 1000,'fontsize',16,'color',[.2 .4 .8])
        m_text(-67, 38, 'Gulf Stream','FontSize',17,'FontWeight','normal','color',[0.2, 0.6, 0.2])
        % #################################################################
        
        
        % #################################################################
        % Upper 55m Neutral Density                 #######################
        hold on
        [C123,h123]= m_contour(lon_IAP,lat_IAP,gamma_ATL_clim',[26.6 26.6],'color',[0.5, 0.5, 0.5],'linewidth',2.0);
        v123=26.5;
        clabel(C123,h123,v123,'labelspacing', 1000,'fontsize',16,'color',[.2 .2 .2])
        hold on
        [C14,h14]  = m_contour(lon_IAP,lat_IAP,gamma_ATL_clim',[27.3 27.3],'color',[0.4, 0.4, 0.4],'linewidth',2.0);
        v14=27.2;
        clabel(C14,h14,v14,   'labelspacing', 1000,'fontsize',16,'color',[.2 .2 .2])
        hold on
        [C15,h15]  = m_contour(lon_IAP,lat_IAP,gamma_ATL_clim',[27.6 27.6],'color',[0.3, 0.3, 0.3],'linewidth',2.0);
        v15=27.6;
        clabel(C15,h15,v15,   'labelspacing',1000,'fontsize',16,'color',[.2 .2 .2])
        % #################################################################
        
        
        hold on
        m_grid('box','on','tickdir','in','linestyle','none','LineWidth',1.5,'ticklen',0.01,'fontsize',19,...
                    'xaxislocation','bottom','xtick',[-180:20:180],'Rotation',0,...
                    'yaxislocation','left','ytick',[-80:10:80]);
        m_coast('patch',[0.6 0.6 0.6],'edgecolor',[0.4 0.4 0.4]); 

        hold on;
        clear color color0 
        color=cbrewer('div', 'RdBu', 48,'pchip');
        color0(1:40,:) = color(size(color,1):-1:9,:);
        clear color
        color=cbrewer('div', 'RdBu', 60,'pchip');
        color0(21:40,:) = color(30:-1:11,:);
        colormap(gca,color0)
        caxis([-1.2 1.2]);
        xlabel('Longitude','fontsize',19);
        
        title('e. Trend of upper-limb thickness','fontsize',22,'FontWeight','bold')
        grid on
        
        hBar32 = colorbar('EastOutside');
        get(hBar32, 'Position') ;
        set(hBar32, 'Position', [ixs+2.86*ixw+2*ixd++0.006 iys+0.2*iyw+0*iyd 0.008 0.6*iyw]);
        set(hBar32,'ytick',-1.2:0.6:1.2,'yticklabel',{'<-12','-6','0','6','>12'},'fontsize',19,'FontName','Arial','LineWidth',1.2,'TickLength',0.057);
        ylabel(hBar32, '[ m / decade ]','rotation',90,'fontsize',19);
        % #################################################################
% #########################################################################

cd('/Users/**/8_AMOC_Streamfunction/')
% #########################################################################
% #########################################################################    
      

