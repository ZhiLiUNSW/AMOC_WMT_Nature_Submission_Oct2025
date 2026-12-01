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
%% ED FIGURE 6: AMOC DECOMPOSITION AT 16N, 26N, AND 47N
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
% PLOTTING - AMOC Streamfunction decomposition at 16N, 26N, and 47N, All Datasets
clc;
clear line* pos* bar*
% ######################################################################### 
   figure('Color',[1 1 1]);  %create a new figure of white color background
   ixs = 0.04; ixe = 0.02;  ixd = 0.040; ixw = (1-ixs-ixe-2*ixd)/3;
   iys = 0.10; iye = 0.10;  iyd = 0.050; iyw = (1-iys-iye-0*iyd)/1;
   pos{11}  = [ixs+0*ixw+0*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
   pos{12}  = [ixs+1*ixw+1*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
   pos{13}  = [ixs+2*ixw+2*ixd  iys+0*iyw+0*iyd   ixw 1.0*iyw]; 
% ######################################################################### 
    clear color color0 
    color0=cbrewer('div', 'RdBu', 40,'pchip');
    color0=color0(size(color0,1):-1:1,:);
% #########################################################################


% #########################################################################
subplot('position',pos{11})
% AMOC at 16N and decomposition
    % #####################################################################
    % Annual Mean Streamfunction
    % AMOC at 345S,              Ensemble Mean, 15-Year Running Mean
    AMOC_time_16N_decomp(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_16N_decomp(:,1:5),2),'movmean', 15)'; % Max at 345S
    line_ESM_345S         = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_345S,'color',[0.850, 0.325, 0.098],'LineWidth',5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    % #####################################################################
    
    % #####################################################################
    % Patching of STD of AMOC-UP (IW layer)
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_16N_decomp,2)
        AMOC_time_max_ESM_15_yr(:,k) = runmean(AMOC_time_16N_decomp(:,k),7);
    end 
    AMOC_time_max_ESM_15_yr(65:end,3) = runmean(AMOC_time_16N_decomp(65:end,3),7);
    AMOC_time_max_ESM_15_yr(16:end,4) = runmean(AMOC_time_16N_decomp(16:end,4),7);

    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:length(time_ann_IAP)
        AMOC_time(:,1)=AMOC_time_max_ESM_15_yr(year,:)';
        count=1;
        for k=1:size(AMOC_time_max_ESM_15_yr,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_max_ESM_std(year,1)=std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of 2*STD
    AMOC_time_max_ESM_2std(:,1)=nanmean(AMOC_time_max_ESM_15_yr(:,:),2) + runmean(AMOC_time_max_ESM_std,0);
    AMOC_time_max_ESM_2std(:,2)=nanmean(AMOC_time_max_ESM_15_yr(:,:),2) - runmean(AMOC_time_max_ESM_std,0);
    clear AMOC_time_max_ESM_std AMOC_time_max_ESM_15_yr
    hp1=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_max_ESM_2std(9:end-6,2)' fliplr(AMOC_time_max_ESM_2std(9:end-6,1)')],'b');
    set(hp1,'facecolor',[0.5, 0.8, 0.85],'edgecolor','none','FaceAlpha',0.6)
    clear AMOC_time_max_ESM_2std
    hold on
    % #####################################################################
    

    % #####################################################################
    % #####################################################################
    % MOVE 16N AMOC over 2000-2022
    % 12-Month Running Mean
    cd('/Users/**/9_AMOC_16N_MOVE/')
    AMOC_MOVE_16N_Daily  = ncread('OS_MOVE_20000206-20221014_DPR_VOLUMETRANSPORT.nc','TRANSPORT_TOTAL'); % Every Two Days
    AMOC_MOVE_16N_Time   = ncread('OS_MOVE_20000206-20221014_DPR_VOLUMETRANSPORT.nc','TIME');            % Every Two Days
    AMOC_MOVE_16N_Daily    (AMOC_MOVE_16N_Daily > 1e10) = NaN;
    AMOC_MOVE_16N_Time     (AMOC_MOVE_16N_Time  > 1e10) = NaN;

    % 12-Month Running Mean
    AMOC_MOVE_16N_12Mon  = smoothdata(AMOC_MOVE_16N_Daily(:,1),'movmean',180); % 12-Month Running Mean
    AMOC_MOVE_16N_12Mon(1:180,1)      =NaN;
    AMOC_MOVE_16N_12Mon(end-179:end,1)=NaN;
    hold on
    line_MOVE_16N        = plot(1950 + AMOC_MOVE_16N_Time/365.25,- AMOC_MOVE_16N_12Mon);
    set(line_MOVE_16N,'color',[0.7, 0.7, 0.8],'LineWidth',  1.5,'linestyle','-');
    clear AMOC_MOVE_16N_12Mon
    
    % 60-Month Running Mean
    AMOC_MOVE_16N_60Mon  = smoothdata(AMOC_MOVE_16N_Daily(:,1),'movmean',900); % 60-Month Running Mean
    AMOC_MOVE_16N_60Mon(1:900,1)      =NaN;
    AMOC_MOVE_16N_60Mon(end-899:end,1)=NaN;
    hold on
    line_MOVE_16N        = plot(1950 + AMOC_MOVE_16N_Time/365.25,- AMOC_MOVE_16N_60Mon);
    set(line_MOVE_16N,'color',[0.5, 0.5, 0.9],'LineWidth',  6.0,'linestyle','-');
    clear AMOC_MOVE_16N_60Mon
    % #####################################################################
    % #####################################################################   
  
    
    
    % #####################################################################
    % #####################################################################
    % SAMBA AMOC
    % #########################################################################
    cd('/Users/**/9_AMOC_35S_SAMBA/')
        % SAMOC Data Analysis Script
        % Loads and plots time series of Meridional Overturning Circulation (MOC) data
        % from the South Atlantic at 34.5°S
        % Loads daily data, computes monthly averages, and plots time series
        filename = 'Upper_Abyssal_Transport_Anomalies.txt';

        % Read the data - skip header lines (start with %) and load numeric data
        fid = fopen(filename, 'rt');
        % Skip header lines
        while true
            line = fgetl(fid);
            if ~contains(line, '%')
                fseek(fid, -numel(line)-2, 'cof');
                break;
            end
        end

        % Read numeric data
        data = textscan(fid, '%f %f %f %f %f %f %f');
        fclose(fid);

        % Extract variables
        year = data{1};
        month = data{2};
        day = data{3};
        hour = data{4};
        minute = data{5};
        upper_cell = data{6};    % Upper-cell transport anomaly (Sv)
        abyssal_cell = data{7};  % Abyssal-cell transport anomaly (Sv)

        % Create datetime array
        dates = datetime(year, month, day, hour, minute, zeros(size(year)));
        time_daily_samba = (2013+252/365.25 :1/365.25: 2017+195/365.25)';

        % Calculate monthly averages
        % Create year-month groups
        [yearMonth, ~, group] = unique([year, month], 'rows');

        % Initialize monthly arrays
        monthly_dates = datetime(yearMonth(:,1), yearMonth(:,2), ones(size(yearMonth,1),1));
        monthly_upper = zeros(size(yearMonth,1),1);
        monthly_abyssal = zeros(size(yearMonth,1),1);

        % Calculate means for each month
        for i = 1:size(yearMonth,1)
            idx = group == i;
            monthly_upper(i) = mean(upper_cell(idx), 'omitnan');
            monthly_abyssal(i) = mean(abyssal_cell(idx), 'omitnan');
        end
    
    hold on
    % daily
    AMOC_time_SAMBA(:,1)         = runmean((upper_cell+17.3),540); % 3-yearrunning mean
    AMOC_time_SAMBA(1:10,1)      = NaN;
    AMOC_time_SAMBA(end-610:end) = NaN;    
    line_SAMBA                   = plot(time_daily_samba, AMOC_time_SAMBA);
    set(line_SAMBA,'color',[0.2, 0.2, 0.2],'LineWidth',  3.5,'linestyle','-');
    % #####################################################################
    % #####################################################################
    
    
    
    % #####################################################################
    % #####################################################################
    % AMOC 345S Max, 15-Year Running Mean
    % Ensemble Mean
    % AMOC 345S Max, 15-Year Running Mean
    AMOC_time_16N_decomp(:,1) = NaN;  
    AMOC_time0(:,1)        = smoothdata(nanmean(AMOC_time_16N_decomp(:,1:5),2),'movmean', 15)'; 
    line_ESM_345S          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_345S,'color',[0.850, 0.325, 0.098],'LineWidth',7.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    
    % AMOC 345S Max by air-sea fluxes
    AMOC_time_16N_decomp_F(:,1) = NaN;  
    AMOC_time0(:,1)        = smoothdata(nanmean(AMOC_time_16N_decomp_F(:,1:5),2),'movmean', 15)'; 
    line_ESM_345S_F        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_345S_F,'color',[0    , 0.447, 0.741],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on

    % AMOC 345S Max by mesoscale mixing
    AMOC_time_16N_decomp_N(:,1) = NaN;  
    AMOC_time0(:,1)        = smoothdata(nanmean(AMOC_time_16N_decomp_N(:,1:5),2),'movmean', 15)'; 
    line_ESM_345S_N        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_345S_N,'color',[0.301, 0.745, 0.933],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    
    
    % #####################################################################
    % AMOC 345S Max by volume change 
    AMOC_time_16N_decomp_dM(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_16N_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_345S_dM      = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_345S_dM,'color',[0.929, 0.694, 0.125],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    % #####################################################################
    

    % #####################################################################
    % AMOC 345S Max by vertical mixing
    AMOC_time_16N_decomp_V(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_16N_decomp_V(:,1:5),2),'movmean', 15)'; 
    line_ESM_345S_V       = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_345S_V,'color',[0.2, 0.7, 0.2],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    % #####################################################################
    

    % AMOC 345S Max by mesoscale and vertical mixing, and volume tendency
    AMOC_time_16N_decomp_N(:,1)  = NaN;  
    AMOC_time_16N_decomp_V(:,1)  = NaN;  
    AMOC_time_16N_decomp_dM(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_16N_decomp_N(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_16N_decomp_V(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_16N_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_345S_MV      = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_345S_MV,'color',[0.6, 0.6, 0.6],'LineWidth',4.5,'linestyle','-.');
    clear AMOC_time0 AMOC_time1
    hold on
    % #####################################################################
    % #####################################################################


    % #####################################################################
    ax1  = gca; 
    leg1 = legend(ax1,[line_ESM_345S line_MOVE_16N line_SAMBA], ...
                  'AMOC at 16\circN',...
                  'MOVE 16\circN array',...
                  'SAMBA 34.5\circS array',...
                  'Location','northeast','FontSize',20,'Orientation','vertical','NumColumns',1);
    legend(ax1,'boxoff')
    set(leg1,'FontSize',20)

    % #####################################################################
    
    set(ax1,'XLim',[1974.5 2025.1], ...
        'XTick',1975:10:2025, ...
        'XTickLabel',{'1975','1985','1995','2005','2015','2025'}, ...
        'YLim',[-0.6 24.6], ...
        'YTick',1:3:25, ...
        'YTickLabel',{'1','4','7','10','13','16','19','22','25'}, ...
        'FontSize',22);
    ylabel(ax1,'[ Sv ]','color','k','fontsize',22) 
    xlabel(ax1,' Year ','color','k','fontsize',22) 
    title( ax1,'a. AMOC decomposition at 16\circN','color','k','fontsize',24)
    grid(  ax1,'off')
% #########################################################################
% #########################################################################



% #########################################################################
% #########################################################################
subplot('position',pos{12})
% AMOC at 26N and decomposition

    % #####################################################################
    % Annual Mean Streamfunction
    % AMOC at 26N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    % #####################################################################

    
    % #################################################################
    % Patching of STD of AMOC-UP (IW layer)
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_26N_decomp,2)
        AMOC_time_max_ESM_15_yr(:,k) = runmean(AMOC_time_26N_decomp(:,k),7);
    end 
    AMOC_time_max_ESM_15_yr(65:end,3) = runmean(AMOC_time_26N_decomp(65:end,3),7);
    AMOC_time_max_ESM_15_yr(16:end,4) = runmean(AMOC_time_26N_decomp(16:end,4),7);

    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:length(time_ann_IAP)
        AMOC_time(:,1)=AMOC_time_max_ESM_15_yr(year,:)';
        count=1;
        for k=1:size(AMOC_time_max_ESM_15_yr,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_max_ESM_std(year,1)=std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of 2*STD
    AMOC_time_max_ESM_2std(:,1)=nanmean(AMOC_time_max_ESM_15_yr(:,:),2) + runmean(AMOC_time_max_ESM_std,0);
    AMOC_time_max_ESM_2std(:,2)=nanmean(AMOC_time_max_ESM_15_yr(:,:),2) - runmean(AMOC_time_max_ESM_std,0);
    clear AMOC_time_max_ESM_std AMOC_time_max_ESM_15_yr
    hp1=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_max_ESM_2std(9:end-6,2)' fliplr(AMOC_time_max_ESM_2std(9:end-6,1)')],'b');
    set(hp1,'facecolor',[0.5, 0.8, 0.85],'edgecolor','none','FaceAlpha',0.6)
    clear AMOC_time_max_ESM_2std
    hold on
    % #################################################################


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
    % 12-Month Running Mean
    amoc_sigma_10day_12Mon  = smoothdata(amoc_sigma_10day_corr,'movmean',36);
    amoc_sigma_10day_12Mon(     1: 36,1) = NaN;
    amoc_sigma_10day_12Mon(end-35:end,1) = NaN;
    hold on
    line_RAPID             = plot(tme_RAPID_10day,amoc_sigma_10day_12Mon);
    set(line_RAPID,    'color',[0.7, 0.7, 0.7],'LineWidth',  1.5,'linestyle','-'); 
    clear amoc_sigma_10day_12Mon
    % #####################################################################
    % 60-Month Running Mean
    amoc_sigma_mon_60Mon    = smoothdata(amoc_sigma_mon_corr,'movmean',60);
    amoc_sigma_mon_60Mon(     1: 30,1) = NaN;
    amoc_sigma_mon_60Mon(end-29:end,1) = NaN;
    hold on
    line_RAPID             = plot(tme_RAPID_10day(2:3:end-2,1),amoc_sigma_mon_60Mon);
    set(line_RAPID,    'color',[0.1, 0.1, 0.1],'LineWidth',  6.0,'linestyle','-'); 
    % #####################################################################
    % #####################################################################
    
    
    % Ensemble Mean
    % AMOC 26N Max, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',7.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    
    % AMOC 26N Max by air-sea fluxes
    AMOC_time_26N_decomp_F(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_26N_decomp_F(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_F        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_F,'color',[0    , 0.447, 0.741],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    disp(['AMOC 26N: Air-Sea is ',num2str(nanmean(nanmean(AMOC_time_26N_decomp_F(65:end,2:5),2),1)./nanmean(nanmean(AMOC_time_26N_decomp(65:end,2:5),2),1).*100),'% of Total AMOC'])
    

    % AMOC 26N Max by mesoscale mixing
    AMOC_time_26N_decomp_N(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_26N_decomp_N(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_N        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_N,'color',[0.301, 0.745, 0.933],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    
    % #####################################################################
    % AMOC 26N Max by vertical mixing
    AMOC_time_26N_decomp_V(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_26N_decomp_V(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_V        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_V,'color',[0.2, 0.7, 0.2],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    % #####################################################################
    
    
    % #####################################################################
    % AMOC 26N Max by volume change 
    AMOC_time_26N_decomp_dM(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_26N_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_dM       = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_dM,'color',[0.929, 0.694, 0.125],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    % #####################################################################
    
    % AMOC 26N Max by mesoscale and vertical mixing, and volume tendency
    AMOC_time_26N_decomp_N(:,1)  = NaN;  
    AMOC_time_26N_decomp_V(:,1)  = NaN;  
    AMOC_time_26N_decomp_dM(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_26N_decomp_N(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_26N_decomp_V(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_26N_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_MV       = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_MV,'color',[0.6, 0.6, 0.6],'LineWidth',4.5,'linestyle','-.');
    clear AMOC_time0 AMOC_time1
    hold on
    % #####################################################################
    % #####################################################################

    
    
    % #####################################################################
    % #####################################################################
    % Hydrographic Sections at 25N, Kanzow at al. (2010)
    % Maximum streamfunction
    hold on
    line_25Nmax_1957=plot((1957+ 9/12)',20.1,'^','MarkerSize',20,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1957,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on   
    line_25Nmax_1981=plot((1981+ 7/12)',17.3,'^','MarkerSize',20,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1981,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_1992=plot((1992+ 6/12)',18.6,'^','MarkerSize',20,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1992,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_1998=plot((1998+ 1/12)',18.1,'^','MarkerSize',20,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1998,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_2004=plot((2004+ 3/12)',17.5,'^','MarkerSize',20,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_2004,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    % #####################################################################  
    % #####################################################################

    % #####################################################################
    ax1  = gca; 
    leg1 = legend(ax1,[line_ESM_26N line_RAPID line_FW2015 line_25N_2004 line_25Nmax_1957], ...
                  'AMOC at 26\circN',...
                  'RAPID 26\circN array',...
                  'Satellite altimetry',...
                  'Hydrographic at 25\circN',...
                  'Max. streamf. at 25\circN',...
                  'Location','northeast','FontSize',20,'Orientation','vertical','NumColumns',1);
    legend(ax1,'boxoff')
    set(leg1,'FontSize',20)

    set(ax1,'XLim',[1974.5 2025.1], ...
            'XTick',1975:10:2025, ...
            'XTickLabel',{'1975','1985','1995','2005','2015','2025'}, ...
            'YLim',[-0.6 24.6], ...
            'YTick',1:3:25, ...
            'YTickLabel',{'1','4','7','10','13','16','19','22','25'}, ...
            'FontSize',22);

    xlabel(ax1,' Year ','color','k','fontsize',22) 
    title( ax1,'b. AMOC decomposition at 26\circN','color','k','fontsize',24)
    grid(  ax1,'off')
% #########################################################################
% #########################################################################
    


% #########################################################################
% #########################################################################
subplot('position',pos{13})
% AMOC at 53N and decomposition
    AMOC_time_SP_Cell_decomp    = AMOC_time_47N_decomp;
    AMOC_time_SP_Cell_decomp_N  = AMOC_time_47N_decomp_N;
    AMOC_time_SP_Cell_decomp_F  = AMOC_time_47N_decomp_F;
    AMOC_time_SP_Cell_decomp_V  = AMOC_time_47N_decomp_V;
    AMOC_time_SP_Cell_decomp_dM = AMOC_time_47N_decomp_dM;
    
    % #####################################################################
    % Annual Mean Streamfunction
    % AMOC at 53N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_SP_Cell_decomp(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_SP_Cell_decomp(:,1:5),2),'movmean', 15)'; % Max at 53N
    line_ESM_53N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_53N,'color',[0.850, 0.325, 0.098],'LineWidth',5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    % #####################################################################

    
    % #################################################################
    % Patching of STD of AMOC-UP (IW layer)
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_SP_Cell_decomp,2)
        AMOC_time_max_ESM_15_yr(:,k) = runmean(AMOC_time_SP_Cell_decomp(:,k),7);
    end 
    AMOC_time_max_ESM_15_yr(65:end,3) = runmean(AMOC_time_SP_Cell_decomp(65:end,3),7);
    AMOC_time_max_ESM_15_yr(16:end,4) = runmean(AMOC_time_SP_Cell_decomp(16:end,4),7);

    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:length(time_ann_IAP)
        AMOC_time(:,1)=AMOC_time_max_ESM_15_yr(year,:)';
        count=1;
        for k=1:size(AMOC_time_max_ESM_15_yr,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_max_ESM_std(year,1)=std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of 2*STD
    AMOC_time_max_ESM_2std(:,1)=nanmean(AMOC_time_max_ESM_15_yr(:,:),2) + runmean(AMOC_time_max_ESM_std,0);
    AMOC_time_max_ESM_2std(:,2)=nanmean(AMOC_time_max_ESM_15_yr(:,:),2) - runmean(AMOC_time_max_ESM_std,0);
    clear AMOC_time_max_ESM_std AMOC_time_max_ESM_15_yr
    hp1=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_max_ESM_2std(9:end-6,2)' fliplr(AMOC_time_max_ESM_2std(9:end-6,1)')],'b');
    set(hp1,'facecolor',[0.5, 0.8, 0.85],'edgecolor','none','FaceAlpha',0.6)
    clear AMOC_time_max_ESM_2std
    hold on
    % #################################################################

        
    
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
    set(line_OSNAP,'color',[0.9, 0.7, 0.2],'LineWidth',  5.5,'linestyle','-');
    clear tme_OSNAP MOC_OSNAP_Mon
    % #####################################################################
    % #####################################################################


    % #####################################################################
    % #####################################################################
    % SCOTIA 53N AMOC over 2004-2026, v8.1
    cd('/Users/**/9_AMOC_53N_SCOTIA/v8.1/')
    load SCOTIA_timeseries.mat
    AMOC_SCOTIA_53N_Mon   = MOC'; clear MOC
    AMOC_SCOTIA_53N_Time  = t;
    
    % 12-Month Running Mean
    AMOC_SCOTIA_53N_12Mon  = smoothdata(AMOC_SCOTIA_53N_Mon(:,1),'movmean',12); % 12-Month Running Mean
    AMOC_SCOTIA_53N_12Mon(1:12,1)      =NaN;
    AMOC_SCOTIA_53N_12Mon(end-11:end,1)=NaN;
    hold on
    line_SCOTIA_53N        = plot((AMOC_SCOTIA_53N_Time +15)/365.25, AMOC_SCOTIA_53N_12Mon);
    set(line_SCOTIA_53N,'color',[0.6, 0.8, 0.6],'LineWidth',  1.5,'linestyle','-');
    clear AMOC_SCOTIA_53N_12Mon
    
    % 60-Month Running Mean
    AMOC_SCOTIA_53N_60Mon  = smoothdata(AMOC_SCOTIA_53N_Mon(:,1),'movmean',60); % 60-Month Running Mean
    AMOC_SCOTIA_53N_60Mon(1:60,1)      =NaN;
    AMOC_SCOTIA_53N_60Mon(end-59:end,1)=NaN;
    hold on
    line_SCOTIA_53N        = plot((AMOC_SCOTIA_53N_Time +15)/365.25, AMOC_SCOTIA_53N_60Mon);
    set(line_SCOTIA_53N,'color',[0.4, 0.8, 0.4],'LineWidth',  5.5,'linestyle','-');
    clear AMOC_SCOTIA_53N_60Mon
    % #####################################################################
    % #####################################################################   
  
    
    % #####################################################################
    % #####################################################################
    % NOAC 47N AMOC over 1993-2018
    % 12-Month Running Mean
    cd('/Users/**/9_AMOC_47N_NOAC/')
    AMOC_NOAC_47N_Mon = readmatrix('NOAC_AMOC.tab','FileType','text');
    AMOC_NOAC_47N_Mon (:,1) = (1993 :1/12: 2018)';

    % 12-Month Running Mean
    AMOC_NOAC_47N_12Mon  = smoothdata(AMOC_NOAC_47N_Mon(:,2),'movmean',12); % 12-Month Running Mean
    AMOC_NOAC_47N_12Mon(1:12,1)      =NaN;
    AMOC_NOAC_47N_12Mon(end-11:end,1)=NaN;
    hold on
    line_NOAC_47N        = plot(AMOC_NOAC_47N_Mon(:,1), AMOC_NOAC_47N_12Mon);
    set(line_NOAC_47N,'color',[0.7, 0.7, 0.9],'LineWidth',  1.5,'linestyle','-');
    clear AMOC_NOAC_47N_12Mon
    
    % 60-Month Running Mean
    AMOC_NOAC_47N_60Mon  = smoothdata(AMOC_NOAC_47N_Mon(:,2),'movmean',60); % 12-Month Running Mean
    AMOC_NOAC_47N_60Mon(1:60,1)      =NaN;
    AMOC_NOAC_47N_60Mon(end-59:end,1)=NaN;
    hold on
    line_NOAC_47N        = plot(AMOC_NOAC_47N_Mon(:,1), AMOC_NOAC_47N_60Mon);
    set(line_NOAC_47N,'color',[0.5, 0.5, 0.9],'LineWidth',  5.0,'linestyle','-');
    clear AMOC_NOAC_47N_60Mon
    % #####################################################################
    % #####################################################################  
    
    
    % #####################################################################
    % #####################################################################
    % Ensemble Mean
    % AMOC 53N Max, 15-Year Running Mean
    AMOC_time_SP_Cell_decomp(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_SP_Cell_decomp(:,1:5),2),'movmean', 15)'; 
    line_ESM_53N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_53N,'color',[0.850, 0.325, 0.098],'LineWidth',7.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    
    % AMOC 53N Max by air-sea fluxes
    AMOC_time_SP_Cell_decomp_F(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_SP_Cell_decomp_F(:,1:5),2),'movmean', 15)'; 
    line_ESM_53N_F        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_53N_F,'color',[0    , 0.447, 0.741],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on

    % AMOC 53N Max by mesoscale mixing
    AMOC_time_SP_Cell_decomp_N(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_SP_Cell_decomp_N(:,1:5),2),'movmean', 15)'; 
    line_ESM_53N_N        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_53N_N,'color',[0.301, 0.745, 0.933],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    
    % #####################################################################
    % AMOC 53N Max by vertical mixing
    AMOC_time_SP_Cell_decomp_V(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_SP_Cell_decomp_V(:,1:5),2),'movmean', 15)'; 
    line_ESM_53N_V        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_53N_V,'color',[0.2, 0.7, 0.2],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    % #####################################################################
    
    
    % #####################################################################
    % AMOC 53N Max by volume change 
    AMOC_time_SP_Cell_decomp_dM(:,1) = NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_SP_Cell_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_53N_dM       = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_53N_dM,'color',[0.929, 0.694, 0.125],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    hold on
    % #####################################################################
    
    
    % AMOC 53N Max by mesoscale and vertical mixing, and volume tendency
    AMOC_time_SP_Cell_decomp_N(:,1) = NaN;  
    AMOC_time_SP_Cell_decomp_V(:,1) = NaN;  
    AMOC_time_SP_Cell_decomp_dM(:,1)= NaN;  
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_time_SP_Cell_decomp_N(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_SP_Cell_decomp_V(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_SP_Cell_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_53N_MV       = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_53N_MV,'color',[0.6, 0.6, 0.6],'LineWidth',4.5,'linestyle','-.');
    clear AMOC_time0 AMOC_time1
    hold on
    % #####################################################################
    % #####################################################################


    % #####################################################################
    ax1  = gca; 
    leg1 = legend(ax1,[line_ESM_53N line_OSNAP line_SCOTIA_53N line_NOAC_47N], ...
                  'AMOC at 47\circN',...
                  'OSNAP subpolar array',...
                  'SCOTIA',...
                  'NOAC 47\circN array',...
                  'Location','northeast','FontSize',20,'Orientation','vertical','NumColumns',1);
    legend(ax1,'boxoff')
    set(leg1,'FontSize',20)
    % #####################################################################
    ax2  = axes('Position',get(ax1,'Position'), ...
               'Color','none','XColor','none','YColor','none', ...
               'HitTest','off','PickableParts','none');  % not interactive
    leg2 = legend(ax2,[line_ESM_26N_F line_ESM_26N_N line_ESM_26N_V line_ESM_26N_dM line_ESM_26N_MV], ...
                  'Air-sea fluxes',...
                  'Meso. mixing',...
                  'Vertical mixing',...
                  'Volume tendency',...
                  'Mixing and vol. tend.',...
                  'Location','east','FontSize',20,'Orientation','vertical');
    title( leg2,'AMOC decomposition terms','fontsize',20','color',[0.850, 0.325, 0.098])
    legend(ax2,'boxoff')
    set(leg2,'FontSize',20)
    set(leg2,'Position',[ixs+2.78*ixw+1*ixd iys+0.34*iyw 0.0*ixw 0.0*iyw]) 
    % #####################################################################

    set(ax1,'XLim',[1974.5 2025.1], ...
            'XTick',1975:10:2025, ...
            'XTickLabel',{'1975','1985','1995','2005','2015','2025'}, ...
            'YLim',[-0.6 24.6], ...
            'YTick',1:3:25, ...
            'YTickLabel',{'1','4','7','10','13','16','19','22','25'}, ...
            'FontSize',22);
        
    xlabel(ax1,' Year ','color','k','fontsize',22) 
    title( ax1,'c. AMOC decomposition at 47\circN','color','k','fontsize',24)
    grid(  ax1,'off')
% #########################################################################


% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction/')
% #########################################################################
% #########################################################################



