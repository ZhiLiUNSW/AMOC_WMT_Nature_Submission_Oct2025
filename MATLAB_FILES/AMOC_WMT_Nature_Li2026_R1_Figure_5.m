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
%% FIGURE 5: AMOC AT 26N FROM OBS AND CMIP6 IN HISTORICAL AND FUTURE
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
% 13. CMIP6 AMOC at 26N
cd('/Users/**/9_AMOC_CMIP6_MMM/')
time_CMIP6     = double(ncread('amoc_26N_all.nc','time'));
AMOC_26N_CMIP6 = double(ncread('amoc_26N_all.nc','var'));
AMOC_50N_CMIP6 = double(ncread('amoc_50N_all.nc','var'));
% #########################################################################
% #########################################################################



% #########################################################################
% #########################################################################
% PLOTTING - AMOC AT 26N FROM OBS AND CMIP6 IN HISTORICAL AND FUTURE
clc;
clear line* pos* bar*
% ######################################################################### 
   figure('Color',[1 1 1]);  %create a new figure of white color background
   ixs = 0.16; ixe = 0.16;  ixd = 0.040; ixw = (1-ixs-ixe-0*ixd)/1;
   iys = 0.16; iye = 0.16;  iyd = 0.060; iyw = (1-iys-iye-0*iyd)/1;

   pos{11}  = [ixs+0.0*ixw+0.0*ixd  iys+0*iyw+0*iyd  0.1*ixw 1.0*iyw]; 
   pos{12}  = [ixs+0.1*ixw+0.0*ixd  iys+0*iyw+0*iyd  0.9*ixw 1.0*iyw]; 
% ######################################################################### 
    clear color color0 
    color0=cbrewer('div', 'RdBu', 40,'pchip');
    color0=color0(size(color0,1):-1:1,:);
% #########################################################################


% #########################################################################
% #########################################################################
subplot('position',pos{11})
    % #####################################################################
    % Annual Mean Streamfunction
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',1,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    % #####################################################################

    
    % #####################################################################
    % Patching of STD of Annual Mean AMOC Strength
    hold on
    hp_1975      = patch([1940 1940 1975 1975],[0 30 30 0],'b','FaceAlpha',0.6);
    set    (hp_1975, 'facecolor',[0.8, 0.8, 0.7],'edgecolor','none')
    alpha  (hp_1975,  0.20);
    uistack(hp_1975, 'bottom')   
    text(1978, 14.5,'1975',    'rotation',90,'fontsize',20);
    text(2026, 12.1,'SSP5-8.5','rotation',0, 'fontsize',20);
    % #####################################################################
    

    % #################################################################
    % AMOC 26N from CMIP6, 15-Year Running Mean
    for num_esm = 1:16
        AMOC_26N_CMIP6_ano(:,num_esm)  = smoothdata(nanmean(AMOC_26N_CMIP6(:,num_esm),2),'movmean', 15)' - nanmean(nanmean(AMOC_26N_CMIP6(155:176,num_esm),2),1) + nanmean(nanmean(AMOC_26N_CMIP6(155:176,:),2),1); 
        line_ESM_26N_CMIP6_idi         = plot(time_CMIP6,AMOC_26N_CMIP6_ano(:,num_esm) );                 
        set(line_ESM_26N_CMIP6_idi,'color', [0.7, 0.7, 0.7],'LineWidth',2.0,'linestyle','-');
        clear AMOC_time0
        hold on
    end
    % #################################################################
    
    
    % #################################################################
    % Patching of STD of CMIP6 AMOC 26N
    % STD of 15-Year running mean AMOC ESM
    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:size(time_CMIP6,1)
        AMOC_time(:,1)=AMOC_26N_CMIP6_ano(year,:)';
        count=1;
        for k=1:size(AMOC_26N_CMIP6_ano,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_max_ESM_std(year,1) = std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of 2*STD
    AMOC_time_max_ESM_2std(:,1)=nanmean(AMOC_26N_CMIP6_ano(:,:),2) + runmean(AMOC_time_max_ESM_std,0);
    AMOC_time_max_ESM_2std(:,2)=nanmean(AMOC_26N_CMIP6_ano(:,:),2) - runmean(AMOC_time_max_ESM_std,0);
    clear AMOC_time_max_ESM_std AMOC_time_max_ESM_15_yr
    hp_cmip=patch([time_CMIP6(1:end-0,1)' fliplr(time_CMIP6(1:end-0,1)')],[AMOC_time_max_ESM_2std(1:end-0,2)' fliplr(AMOC_time_max_ESM_2std(1:end-0,1)')],'b');
    set(hp_cmip,'facecolor',[0.7, 0.70, 0.70],'edgecolor','none','FaceAlpha',0.7)
    clear AMOC_time_max_ESM_2std
    hold on
    % #################################################################
    
    
    % #################################################################
    % AMOC 26N from CMIP6, 15-Year Running Mean
    for num_esm = 1:16
        AMOC_26N_CMIP6_ano(:,num_esm)  = smoothdata(nanmean(AMOC_26N_CMIP6(:,num_esm),2),'movmean', 15)' - nanmean(nanmean(AMOC_26N_CMIP6(155:176,num_esm),2),1) + nanmean(nanmean(AMOC_26N_CMIP6(155:176,:),2),1); 
        line_ESM_26N_CMIP6_idi         = plot(time_CMIP6,AMOC_26N_CMIP6_ano(:,num_esm) );                 
        set(line_ESM_26N_CMIP6_idi,'color', [0.7, 0.7, 0.7],'LineWidth',2.0,'linestyle','-');
        clear AMOC_time0
        hold on
    end
    % #################################################################
    % #####################################################################
    % #####################################################################
    
   
    
    % #####################################################################
    % #####################################################################
    % Patching of STD of OBS AMOC 26N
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
    % #####################################################################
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
    % AMOC 26N Max, 15-Year Running Mean
    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,2),2),'movmean', 15); 
    line_IW_IAPv42        = plot(time_ann_IAP,AMOC_time0);    
    set(line_IW_IAPv42,'color',[0.850, 0.325, 0.098],'LineWidth',2.5,'linestyle',':');
    clear AMOC_time0 

    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,3),2),'movmean', 15); 
    line_IW_RG18          = plot(time_ann_IAP(65:end,1),AMOC_time0(65:end,1));    
    set(line_IW_RG18,'color',[0.466, 0.674, 0.188],'LineWidth',2.5,'linestyle',':'); %0.2, 0.8, 0.2
    clear AMOC_time0 
    
    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(16:end,4),2),'movmean', 15); 
    line_IW_Ishii         = plot(time_ann_ISHII,AMOC_time0);    
    set(line_IW_Ishii,'color',[0    , 0.447, 0.741],'LineWidth',2.5,'linestyle','--');
    clear AMOC_time0 
    
    % EN4 from 1940 to 2025
    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,5),2),'movmean', 15); 
    line_IW_EN4           = plot(time_ann_IAP,AMOC_time0);  
    set(line_IW_EN4,'color',[0.929, 0.694, 0.125],'LineWidth',2.0,'linestyle',':');
    clear AMOC_time0 
    % ###############################################
    
    
    % #####################################################################
    % AMOC 26N from CMIP6, 5/7/11/15-Year Running Mean
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_26N_CMIP6(:,:),2),'movmean', 15); 
    line_ESM_26N_CMIP6    = plot(time_CMIP6,AMOC_time0);                 
    set(line_ESM_26N_CMIP6,'color',[0.2, 0.2, 0.2],'LineWidth',10.5,'linestyle','-');
    clear AMOC_time0
    hold on
    % #####################################################################
    
    
    % #####################################################################
    % Reconstruction 
    % AMOC 26N Max, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',10.5,'linestyle',':');
    clear AMOC_time0 AMOC_time1
    hold on
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',1.5,'linestyle','-');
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
    xlim([1954.6 1975])
    set(gca,'XTick',1955:20:2100)
    set(gca,'XTickLabel',{'1955',[]},'fontsize',24)
    ylim([7 22.5]);
    set(gca,'YTick',7:3:25)
    set(gca,'YTickLabel',{'7','10','13','16','19','22','25'},'fontsize',24)
    grid on
    set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
    ylabel('[ Sv ]','color','k','fontsize',24) % left y-axis
% #########################################################################
% #########################################################################
    


% #########################################################################
% #########################################################################
subplot('position',pos{12})
    % #####################################################################
    % Annual Mean Streamfunction
    % AMOC at 26N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',5,'linestyle','-');
    clear AMOC_time0 AMOC_time1
    % #####################################################################
    

    % #####################################################################
    hold on 
    line_2025    = plot(2025*ones(length((15.5:25)')), (15.5:25)', '--');  
    set( line_2025,'linestyle','--','color',[0.8, 0.8, 0.8],'linewidth',1.0);
    % #####################################################################

    
    % #################################################################
    % AMOC 26N from CMIP6, 15-Year Running Mean
    for num_esm = 1:16
        AMOC_26N_CMIP6_ano(:,num_esm)  = smoothdata(nanmean(AMOC_26N_CMIP6(:,num_esm),2),'movmean', 15)' - nanmean(nanmean(AMOC_26N_CMIP6(155:176,num_esm),2),1) + nanmean(nanmean(AMOC_26N_CMIP6(155:176,:),2),1); 
        line_ESM_26N_CMIP6_idi         = plot(time_CMIP6,AMOC_26N_CMIP6_ano(:,num_esm) );                 
        set(line_ESM_26N_CMIP6_idi,'color', [0.7, 0.7, 0.7],'LineWidth',2.0,'linestyle','-');
        clear AMOC_time0
        hold on
    end
    % #################################################################
    
    
    % #################################################################
    % Patching of STD of CMIP6 AMOC 26N
    % STD of 15-Year running mean AMOC ESM
    % Standard Deviation of Each Year, Given by All Products Available
    for year=1:size(time_CMIP6,1)
        AMOC_time(:,1)=AMOC_26N_CMIP6_ano(year,:)';
        count=1;
        for k=1:size(AMOC_26N_CMIP6_ano,2)
            if isnan(AMOC_time(k,1))==0
               AMOC_time_noNaN(count,1)=AMOC_time(k,1);
               count=count+1;
            end
        end
        clear count k AMOC_time
        AMOC_time_max_ESM_std(year,1) = std(AMOC_time_noNaN(:,1),1,1);
        clear AMOC_time_noNaN
    end
    % Pacthing of 2*STD
    AMOC_time_max_ESM_2std(:,1)=nanmean(AMOC_26N_CMIP6_ano(:,:),2) + runmean(AMOC_time_max_ESM_std,0);
    AMOC_time_max_ESM_2std(:,2)=nanmean(AMOC_26N_CMIP6_ano(:,:),2) - runmean(AMOC_time_max_ESM_std,0);
    clear AMOC_time_max_ESM_std AMOC_time_max_ESM_15_yr
    hp_cmip=patch([time_CMIP6(1:end-0,1)' fliplr(time_CMIP6(1:end-0,1)')],[AMOC_time_max_ESM_2std(1:end-0,2)' fliplr(AMOC_time_max_ESM_2std(1:end-0,1)')],'b');
    set(hp_cmip,'facecolor',[0.7, 0.70, 0.70],'edgecolor','none','FaceAlpha',0.7)
    clear AMOC_time_max_ESM_2std
    hold on
    % #################################################################
    
    
    % #################################################################
    % AMOC 26N from CMIP6, 15-Year Running Mean
    for num_esm = 1:16
        AMOC_26N_CMIP6_ano(:,num_esm)  = smoothdata(nanmean(AMOC_26N_CMIP6(:,num_esm),2),'movmean', 15)' - nanmean(nanmean(AMOC_26N_CMIP6(155:176,num_esm),2),1) + nanmean(nanmean(AMOC_26N_CMIP6(155:176,:),2),1); 
        line_ESM_26N_CMIP6_idi         = plot(time_CMIP6,AMOC_26N_CMIP6_ano(:,num_esm) );                 
        set(line_ESM_26N_CMIP6_idi,'color', [0.7, 0.7, 0.7],'LineWidth',2.0,'linestyle','-');
        clear AMOC_time0
        hold on
    end
    % #################################################################
    % #####################################################################
    % #####################################################################
    
   
    
    % #####################################################################
    % #####################################################################
    % Patching of STD of OBS AMOC 26N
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
    % #####################################################################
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
    AMOC_FW2015(     1: 30,1) = NaN;
    AMOC_FW2015(end-29:end,1) = NaN;
    line_FW2015               = plot(tme_AMOC_FW2015,AMOC_FW2015);
    set(line_FW2015,'color',    [0.694, 0.384, 0.556],'LineWidth',  3.0,'linestyle','-');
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
    % 60-Month Running Mean
    amoc_sigma_mon_60Mon    = smoothdata(amoc_sigma_mon_corr,'movmean',60);
    amoc_sigma_mon_60Mon(     1: 30,1) = NaN;
    amoc_sigma_mon_60Mon(end-29:end,1) = NaN;
    hold on
    line_RAPID             = plot(tme_RAPID_10day(2:3:end-2,1),amoc_sigma_mon_60Mon);
    set(line_RAPID,    'color',[0.1, 0.1, 0.1],'LineWidth',  3.0,'linestyle','-'); 
    % #####################################################################
    % #####################################################################
    

    % #####################################################################
    % #####################################################################
    % #####################################################################
    % AMOC 26N from CMIP6, 5/7/11/15-Year Running Mean
    AMOC_time0(:,1)       = smoothdata(nanmean(AMOC_26N_CMIP6(:,:),2),'movmean', 15); 
    line_ESM_26N_CMIP6    = plot(time_CMIP6,AMOC_time0);                 
    set(line_ESM_26N_CMIP6,'color',[0.2, 0.2, 0.2],'LineWidth',10.5,'linestyle','-');
    clear AMOC_time0
    hold on
    % #####################################################################
    
    
    % #####################################################################
    % OBS AMOC 26N Max, 15-Year Running Mean
    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,2),2),'movmean', 15); 
    line_IW_IAPv42        = plot(time_ann_IAP,AMOC_time0);    
    set(line_IW_IAPv42,'color',[0.850, 0.325, 0.098],'LineWidth',2.5,'linestyle','-');
    clear AMOC_time0 

    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,3),2),'movmean', 15); 
    line_IW_RG18          = plot(time_ann_IAP(65:end,1),AMOC_time0(65:end,1));    
    set(line_IW_RG18,'color',[0.466, 0.674, 0.188],'LineWidth',2.5,'linestyle','-'); %0.2, 0.8, 0.2
    clear AMOC_time0 
    
    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(16:end,4),2),'movmean', 15); 
    line_IW_Ishii         = plot(time_ann_ISHII,AMOC_time0);    
    set(line_IW_Ishii,'color',[0    , 0.447, 0.741],'LineWidth',2.5,'linestyle','-');
    clear AMOC_time0 

    % EN4 from 1940 to 2025
    hold on
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,5),2),'movmean', 15); 
    line_IW_EN4           = plot(time_ann_IAP,AMOC_time0);  
    set(line_IW_EN4,'color',[0.929, 0.694, 0.125],'LineWidth',2.0,'linestyle','-');
    clear AMOC_time0 
    % #####################################################################

    
    % #####################################################################
    % Reconstruction 
    % AMOC 26N Max, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N          = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',10.5,'linestyle','-');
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
    % #####################################################################
    % Fig. 5 legend: reconstruction vs other estimates
    % #####################################################################
    % Invisible handles for column headings and spacing
    ax = gca;
    hHeader1      = line(ax,NaN,NaN,'LineStyle','none','Marker','none');
    hHeader2      = line(ax,NaN,NaN,'LineStyle','none','Marker','none');
    hSpacer       = line(ax,NaN,NaN,'LineStyle','none','Marker','none');
    % Left column: AMOC reconstruction at 26N
    handles_left  = [ ...
                    hHeader1 ...
                    line_ESM_26N ...
                    line_IW_IAPv42 ...
                    line_IW_Ishii ...
                    line_IW_EN4 ...
                    line_IW_RG18 ...
                    hSpacer];
    labels_left   = { ...
                    '\bfReconstructed AMOC' + string(repmat(char(160), 1, 1)), ...
                    'Multi-product mean'+ string(char(160)) + string(char(160)) + string(char(160)), ... % string(repmat(char(160), 1, 3))
                    'IAP', ...
                    'Ishii', ...
                    'EN4', ...
                    'Argo', ...
                    ' '};
    % Right column: other observational and model estimates
    handles_right = [ ...
                    hHeader2 ...
                    line_ESM_26N_CMIP6 ...
                    line_ESM_26N_CMIP6_idi ...
                    line_RAPID ...
                    line_FW2015 ...
                    bar_25N_1957 ...
                    line_25Nmax_1957];
    labels_right  = { ...
                    '\bfOther estimates', ...
                    'CMIP6-MMM (16)', ...
                    'CMIP6 individuals', ...
                    'RAPID 26\circN array', ...
                    'Satellite altimetry', ...
                    'Hydrographic at 25\circN', ...
                    'Max. streamf. at 25\circN'};
    % Combine both columns
    leg1          = legend( ...
                    [handles_left handles_right], ...
                    [labels_left   labels_right], ...
                    'Location','southwest', ...
                    'FontSize',20, ...
                    'Orientation','vertical', ...
                    'NumColumns',2, ...
                    'Interpreter','tex', ...
                    'AutoUpdate','off', ...
                    'Box','off');
    % #####################################################################
    % #####################################################################


    % #####################################################################
    hist_arrow           = annotation('textarrow',[ixs+0.440*ixw ixs+0.380*ixw], [iys+0.95*iyw+0*iyd iys+0.95*iyw+0*iyd],'String','Historical','fontsize',20,'color',[0.2, 0.2, 0.2],'FontWeight','bold','fontname','Helvetica');
    hist_arrow.LineStyle = '-';
    hist_arrow.LineWidth = 1.5;

    futu_arrow           = annotation('textarrow',[ixs+0.633*ixw ixs+0.693*ixw], [iys+0.95*iyw+0*iyd iys+0.95*iyw+0*iyd],'String','Future ','fontsize',20,'color',[0.2, 0.2, 0.2],'FontWeight','bold','fontname','Helvetica');
    futu_arrow.LineStyle = '-';
    futu_arrow.LineWidth = 1.5;
    
    text(2065, 12.7,'SSP5-8.5','rotation',0, 'fontsize',20);
    % #####################################################################
    
    
    % #####################################################################
    xlim([1975 2075])
    set(gca,'XTick',1950:25:2100)
    set(gca,'XTickLabel',{'1950','1975','2000','2025','2050','2075','2100'},'fontsize',24)
    ylim([7 22.5]);
    set(gca,'YTick',7:3:25)
    set(gca,'YTickLabel',{[]},'fontsize',24)
    grid on
    set(gca,'GridColor',[.8 .8 .8],'GridAlpha',0.2,'GridLineStyle','-')
    xlabel(' Year ','color','k','fontsize',24) 
    title('Historical and future evolution of AMOC            ','color','k','fontsize',30)
% #########################################################################
% #########################################################################

   
% #########################################################################
% #########################################################################
cd('/Users/**/9_AMOC_CMIP6_MMM/')
% #########################################################################
% #########################################################################


