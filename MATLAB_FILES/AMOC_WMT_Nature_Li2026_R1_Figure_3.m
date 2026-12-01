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
%% FIGURE 3: AMOC 26N DECOMPOSITION, R1, NATURE ###########################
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
%  Plotting - AMOC Streamfunction at 26N From All Datasets  - 0.05 density bin
clc;
clear line* pos* bar*
% ######################################################################### 
   figure('Color',[1 1 1]);  %create a new figure of white color background
   ixs = 0.05; ixe = 0.02;  ixd = 0.050; ixw = (1-ixs-ixe-2*ixd)/3;
   iys = 0.10; iye = 0.10;  iyd = 0.050; iyw = (1-iys-iye-0*iyd)/1;
   pos{11}  = [ixs+0.0*ixw-0.1*ixd  iys+0*iyw+0*iyd   1.0*ixw         1.0*iyw]; 
   pos{12}  = [ixs+1.0*ixw+0.6*ixd  iys+0*iyw+0*iyd   0.9*ixw         1.0*iyw]; 
   pos{13}  = [ixs+1.9*ixw+1.5*ixd  iys+0*iyw+0*iyd   1.1*ixw+0.5*ixd 1.0*iyw]; 

% ######################################################################### 
    clear color color0 
    color0=cbrewer('div', 'RdBu', 40,'pchip');
    color0=color0(size(color0,1):-1:1,:);
% #########################################################################

   
% #########################################################################
subplot('position',pos{11})
      imagesc(time_ann_IAP,dens_rag_005(1:end),nanmean(AMOC_time_26N_IAPv422_005_LOW,3),'AlphaData',~isnan(nanmean(AMOC_time_26N_IAPv422_005_LOW,3)));

      % ###################################################################
      dens_rag_01 = (21.1: 0.1: 28.9)';
      % Subtropical Cell: MW 24.0 - 26.5
      hold on
      line_STMW = plot((1940:1:2030)', dens_rag_01(30)*ones(length((1940:1:2030)')));
      set(line_STMW,'linestyle','--','color',[0.8, 0.8, 0.8],'linewidth',2.5);
      hold on 
      line_STMW = plot((1940:1:2030)', dens_rag_01(56)*ones(length((1940:1:2030)')));
      set(line_STMW,'linestyle','--','color',[0.8, 0.8, 0.8],'linewidth',2.5);

      % Intermediate Water layer: 26.5 - 27.68
      hold on 
      line_STIW = plot((1940:1:2030)', dens_rag_01(56)*ones(length((1940:1:2030)')));
      set(line_STIW,'linestyle','--','color',[0.6, 0.6, 0.6],'linewidth',2.5);
      hold on 
      line_STIW = plot((1940:1:2030)', dens_rag_01(68)*ones(length((1940:1:2030)')));
      set(line_STIW,'linestyle','--','color',[0.6, 0.6, 0.6],'linewidth',2.5);
      
      % LSW and NADW layer: 26.68 - 28.1
      hold on 
      line_STIW = plot((1940:1:2030)', dens_rag_01(68)*ones(length((1940:1:2030)')));
      set(line_STIW,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.5);
      hold on 
      line_STIW = plot((1940:1:2030)', dens_rag_01(72)*ones(length((1940:1:2030)')));
      set(line_STIW,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.5);
      % ###################################################################

      % ###################################################################
      % Add text on Subtropical and Subpolar Cells, and IW
      text(  1951,24.13, 'Subtropical Cell','fontsize',18,'FontWeight','normal');
      text(  1951,26.73, 'Intermediate Water','fontsize',18,'FontWeight','normal');
      text(  1951,27.93, 'Deep Water','fontsize',18,'FontWeight','normal');
      text(  2008,26.5, '(~300 m)',      'fontsize',17,'FontWeight','normal');
      text(  2008,27.7, '(~1200 m)',     'fontsize',17,'FontWeight','normal');
      % ###################################################################
      
      % ###################################################################
      % plot the depth/sigma0 of the maximum streamfunction at 26N
      % ################################################################### 
      % 10.7 Depth / Sigma0 with the maximum streamfunction at 26N
        AMOC_time_26N_ESM_005    = squeeze(nanmean(AMOC_SFygtn_ESM_005(:, 116:117, :,:),2))./1e6;
        for year = 1:size(AMOC_time_26N_ESM_005,2)
            for num_data = 1 : size(AMOC_time_26N_ESM_005,3)
                if sum(isnan(AMOC_time_26N_ESM_005(:,year,num_data)) == 0) >= 1
                  %AMOC_WMT_gamma(year,num_data) = dens_rag_005(find(squeeze(AMOC_time_26N_ESM_005(:,year,num_data)) == max(squeeze(AMOC_time_26N_ESM_005(:,year,num_data)))),1);

                   max_temp = find( AMOC_time_26N_ESM_005(:,year,num_data) == max(AMOC_time_26N_ESM_005(112:140,year,num_data)));
                   AMOC_WMT_gamma(year,num_data) = dens_rag_005(max_temp,1);
                   clear max_temp
                else
                   AMOC_WMT_gamma(year,num_data) = NaN;
                end
            end
        end
        clear year num_data AMOC_time_26N_ESM_005
      % ####################################################################
      AMOC_WMT_gamma       = nanmean(AMOC_WMT_gamma(:,:),2);
      % trend line
      hold on
      t                    = time_ann_IAP(:,1);   % same x-axis as the plotted data
      idx                  = t >= 1975;
      AMOC_WMT_gamma_trend = polyfit(t(idx), AMOC_WMT_gamma(idx), 1);
      y_trend_line         = polyval(AMOC_WMT_gamma_trend, t(idx));
      line_density_trend   = plot(t(idx), y_trend_line, '-', 'Color', [0.2, 0.2, 0.2], 'LineWidth', 3.5);
      hold on
      line_AMOC_WMT_gamma  = plot(time_ann_IAP(1:end,1),AMOC_WMT_gamma); %clear AMOC_WMT_gamma
      set(line_AMOC_WMT_gamma,'color',[0.2, 0.6, 0.8],'LineWidth', 3.5, 'linestyle','-'); 
      % ################################################################### 
      
      xlim([1950 2025.5])
      set(gca,'XTick',1950:10:2020)
      set(gca,'XTickLabel',{'1950','1960','1970','1980','1990','2000','2010','2020'},'fontsize',22)
      ylim([23 28.3])
      set(gca,'YTick',22:1:29)
      set(gca,'YTickLabel',{'22','23','24','25','26','27','28','29'},'FontSize',22)
      set(gca,'tickdir','in','box','on')
      grid off
      colormap(gca,color0)
      caxis([-30 30]);  
      ylabel('Neutral density [ kg m^{-3} ]','color','k','fontsize',22) % left y-axis
      xlabel(' Year ','color','k','fontsize',22) 
      title('a. AMOC streamfunction at 26\circN','fontsize',24,'FontWeight','bold')

      
hBar1 = colorbar('EastOutside','horizontal');
get(hBar1, 'Position') ;
set(hBar1, 'Position', [ixs+0.001*ixw iys+0.92*iyw+0*iyd 0.31*ixw 0.010]);
set(hBar1,'ytick',-20:10:20,'yticklabel',{'-20','-10','0','10','20'},'fontsize',15,'FontName','Arial','LineWidth',1.2,'TickLength',0.05);
ylabel(hBar1, '[ Sv ]','rotation',0,'fontsize',15);
% #########################################################################



% ######################################################################### 
% Vertical Profiles averaged between 1975 and 2025
subplot('position',pos{12})

      % ###################################################################
      dens_rag_01 = (21.1: 0.1: 28.9)';
      % Subtropical Cell: MW 24.0 - 26.5
      line_STMW = plot((-5:25)',- dens_rag_01(30)*ones(length((-5:25)')));
      set(line_STMW,'linestyle','--','color',[0.8, 0.8, 0.8],'linewidth',2.5);
      hold on 
      line_STMW = plot((-5:25)',- dens_rag_01(56)*ones(length((-5:25)')));
      set(line_STMW,'linestyle','--','color',[0.8, 0.8, 0.8],'linewidth',2.5);

      % Intermediate Water layer: 26.5 - 27.68
      hold on 
      line_STIW = plot((-5:25)',- dens_rag_01(56)*ones(length((-5:25)')));
      set(line_STIW,'linestyle','--','color',[0.6, 0.6, 0.6],'linewidth',2.5);
      hold on 
      line_STIW = plot((-5:25)',- dens_rag_01(68)*ones(length((-5:25)')));
      set(line_STIW,'linestyle','--','color',[0.6, 0.6, 0.6],'linewidth',2.5);
      
      % LSW and NADW layer: 26.68 - 28.1
      hold on 
      line_STIW = plot((-5:25)',- dens_rag_01(68)*ones(length((-5:25)')));
      set(line_STIW,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.5);
      hold on 
      line_STIW = plot((-5:25)',- dens_rag_01(72)*ones(length((-5:25)')));
      set(line_STIW,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.5);
      % ###################################################################
      
      
      % ###################################################################
       % Patching of STD OF OBS AMOC 26N FROM MONTHLY AND ACROSS TIME/DATA
       % STD across time: annual
       AMOC_time_26N_ESM_005    = squeeze(nanmean(AMOC_SFygtn_ESM_005       (:, 116:117, :,:),2))./1e6;
       AMOC_26N_by_dens         = squeeze(nanmean(AMOC_time_26N_ESM_005     (:,  36:end, :),  3));
       
       % STD across datasets
        AMOC_26N_by_dens (AMOC_26N_by_dens ==0) = NaN;
        % Standard Deviation of Each Year, Given by All Products Available
        for dens = 1 : size(AMOC_26N_by_dens,1)
            AMOC_time_26N_ESM_std(dens,1) = std(squeeze(AMOC_26N_by_dens(dens,:)'), 1, 'omitnan');
        end
        % Pacthing of 2*STD
        AMOC_time_26N_ESM_2std(:,1) = nanmean(AMOC_26N_by_dens(:,:),2) + smoothdata(AMOC_time_26N_ESM_std,'movmean', 3).*1;
        AMOC_time_26N_ESM_2std(:,2) = nanmean(AMOC_26N_by_dens(:,:),2) - smoothdata(AMOC_time_26N_ESM_std,'movmean', 3).*1;
        clear AMOC_time_26N_ESM_std 
        hold on
        
        % Construct patch in Sv vs density space
        densVals = dens_rag_005(10:end-6,1);             % density [kg/m^3]
        Sv_upper = AMOC_time_26N_ESM_2std(10:end-6,1)';  % +2? [Sv]
        Sv_lower = AMOC_time_26N_ESM_2std(10:end-6,2)';  % -2? [Sv]

        % Patch requires x = Sv, y = density
        hp1 = patch([Sv_lower fliplr(Sv_upper)], [-densVals' fliplr(-densVals')],'b');
        set(hp1,'facecolor',[0.5, 0.8, 0.85],'edgecolor','none','FaceAlpha',0.8)
        clear AMOC_time_ESM_std
        hold on
      % ###################################################################

 
      % ###################################################################
      % Add text on Subtropical and Subpolar Cells, and IW
      text(  0.1,-25.93, 'Subtropical Cell','fontsize',17,'FontWeight','normal');
      text(  0.1,-27.12, 'Intermediate',    'fontsize',17,'FontWeight','normal');
      text(  0.1,-27.28, 'Water',           'fontsize',17,'FontWeight','normal');
      text( 14.0,-28.02, 'Deep Water',      'fontsize',17,'FontWeight','normal');
      text( 0.1,-26.5, '(~300 m)',          'fontsize',17,'FontWeight','normal');
      text( 0.1,-27.7, '(~1200 m)',         'fontsize',17,'FontWeight','normal');
      % ###################################################################
      
      
      % ###################################################################
      % Add an arrow annotation [x_start x_end] and [y_start y_end]
      % Subpolar Cell from AAIW to NADW
      annotation('arrow', [ixs+1.12*ixw ixs+1.26*ixw], [iys+0.270*iyw iys+0.270*iyw],'Color', [0.301, 0.745, 0.933], 'LineWidth', 7,'HeadWidth', 22, 'HeadLength',18);
      annotation('arrow', [ixs+1.26*ixw ixs+1.12*ixw], [iys+0.080*iyw iys+0.080*iyw],'Color', [0.301, 0.745, 0.933], 'LineWidth', 7,'HeadWidth', 22, 'HeadLength',18);
      
      % Subtropical Cell
      annotation('arrow', [ixs+1.26*ixw ixs+1.12*ixw], [iys+0.380*iyw iys+0.380*iyw],'Color', [0.301, 0.745, 0.933], 'LineWidth', 5,'HeadWidth', 15, 'HeadLength',15);
      annotation('arrow', [ixs+1.12*ixw ixs+1.26*ixw], [iys+0.780*iyw iys+0.780*iyw],'Color', [0.301, 0.745, 0.933], 'LineWidth', 5,'HeadWidth', 15, 'HeadLength',15);
      % ###################################################################  
      
      
      % ################################################################### 
      % Interpolate the sigma to nuetral density at 26N, IAPv4.2
        cd('/Users/**/3_Meridional_Transects/')
        load(['cal_ATL_Basin_Zonal_TS_Density_and_AAIW_Vol_OHC_V6_1_Zonal_TS_Gam_OHC_Vol_1_IAPv42_20042023.mat'],...
              'gamma_ATL_ann','Rh0_ATL_ann','gamma_ATL_mon','Rh0_ATL_mon','dep_IAP')
          
        % ########################################
        % ########################################
        gamma_26N = squeeze(nanmean(nanmean(gamma_ATL_ann(116:117,:,:),3),1))'; clear gamma_ATL_ann
        Rh0_26N   = squeeze(nanmean(nanmean(  Rh0_ATL_ann(116:117,:,:),3),1))'; clear Rh0_ATL_ann
        Rh0_26N0( 1:53,1)                       = (22.0:0.05:24.60)'; 
        Rh0_26N0(53:53+length(Rh0_26N)-1,1)     = Rh0_26N; 
        Rh0_26N                                 = Rh0_26N0; clear Rh0_26N0
        gamma_26N0( 1:53,1)                     = (22.0:0.05:24.60)'; 
        gamma_26N0(53:53+length(gamma_26N)-1,1) = gamma_26N; 
        gamma_26N                               = gamma_26N0; clear gamma_26N0
        % ########################################
        
      Rapid_26N_stream = interp1(sigma_10day-1000,nanmean(stream_sigma_10day(:,:),2),Rh0_26N,'linear');
      hold on 
      line_RAPID  = plot(Rapid_26N_stream(1:316,1),      -gamma_26N(1:316,1));
      set(line_RAPID,'color',[0.3, 0.3, 0.3],'LineWidth',5.0,'linestyle','-'); 
      % ################################################################### 
      
      % ################################################################### 
      % AMOC at 26N over the last 10 years
      hold on
      line_ESM_10yr = plot(nanmean(AMOC_26N_by_dens(:,end-10:end),2), -dens_rag_005);
      set(line_ESM_10yr,'color',[0.8,0.6,0.8],'LineWidth',3.0,'linestyle','-'); 
      
      hold on
      line_ESM = plot(nanmean(AMOC_26N_by_dens,2), -dens_rag_005);
      set(line_ESM,'color',[0.9,0.325,0.098],'LineWidth',7.0,'linestyle','-');
      % ################################################################### 
      
      % ###################################################################  
      leg=legend([line_RAPID line_ESM line_ESM_10yr],...
                  'RAPID array at 26\circN',...
                  'AMOC reconstruction at 26\circN',...
                  '2015-2025',...
                  'Location','northeast','fontsize',17,'Orientation','vertical','NumColumns',1);
      set(leg,'fontsize',17)
      hold on
      legend('boxoff')
      % ###################################################################
      
      xlim([-0.3 20])
      ylim([-28.3 -23.0])
      set(gca,'XTick',0:5:20)
      set(gca,'XTickLabel',{'0','5','10','15','20'},'FontSize',22)
      set(gca,'YTick',-28:1:-22)
      set(gca,'YTickLabel',{'28','27','26','25','24','23','22'},'FontSize',22)
      set(gca,'tickdir','in','box','on')
      grid off

      xlabel(' [ Sv ] ','color','k','fontsize',22) 
      title('b. AMOC at 26\circN','fontsize',24,'FontWeight','bold')
% #########################################################################


% #########################################################################
% #########################################################################
pos{131}  = [ixs+1.90*ixw+1.5*ixd  iys+0*iyw+0*iyd   0.25*ixw+0.0*ixd 1.0*iyw];
pos{132}  = [ixs+2.15*ixw+1.5*ixd  iys+0*iyw+0*iyd   0.85*ixw+0.5*ixd 1.0*iyw];
% #########################################################################
% #########################################################################
% AMOC at 26N and decomposition
subplot('position',pos{131})

    % #####################################################################
    % #####################################################################
    % Annual Mean Streamfunction
    % AMOC at 26N,              Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_main                 = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N              = plot(time_ann_IAP,AMOC_main);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',1.5,'linestyle','-');
    clear AMOC_main AMOC_edge
    % #####################################################################
    % #####################################################################
    
    
    % #####################################################################
    % Patching of STD of Annual Mean AMOC Strength
    hold on
    hp_1975      = patch([1940 1940 1975 1975],[0 30 30 0],'b','FaceAlpha',0.6);
    set    (hp_1975, 'facecolor',[0.6, 0.6, 0.6],'edgecolor','none')
    alpha  (hp_1975,  0.20);
    uistack(hp_1975, 'bottom')        
    % #####################################################################
    
    
    % #####################################################################
    % Patching of STD of AMOC at 26N
    % AMOC at 26N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN; % Remove IAPv4
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_26N_decomp,2)
        AMOC_time_15_yr(:,k) = runmean(AMOC_time_26N_decomp(:,k),7);
    end 
    AMOC_time_15_yr(65:end,3) = runmean(AMOC_time_26N_decomp(65:end,3),7);
    AMOC_time_15_yr(16: 84,4) = runmean(AMOC_time_26N_decomp(16: 84,4),7);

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
    % Pacthing of 1*STD
    AMOC_time_ESM_std(:,1)=nanmean(AMOC_time_15_yr(:,:),2) + runmean(AMOC_time_std,0);
    AMOC_time_ESM_std(:,2)=nanmean(AMOC_time_15_yr(:,:),2) - runmean(AMOC_time_std,0);
    clear AMOC_time_std AMOC_time_15_yr
    hp1=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_ESM_std(9:end-6,2)' fliplr(AMOC_time_ESM_std(9:end-6,1)')],'b');
    set(hp1,'facecolor',[0.5, 0.8, 0.85],'edgecolor','none','FaceAlpha',0.6)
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
    % AMOC 26N, from WOA2023
    hold on
    line_IW_WOA23   = plot((1975:1:1984)',ones(length((1975:1:1984)'),1)*AMOC_time_26N_max_WOA_005_LOW(3,1));    
    set(line_IW_WOA23,'color',[0.5, 0.5, 0.5],'LineWidth',3.0,'linestyle',':');
    hold on
    line_IW_WOA23   = plot((1985:1:1994)',ones(length((1985:1:1994)'),1)*AMOC_time_26N_max_WOA_005_LOW(4,1));    
    set(line_IW_WOA23,'color',[0.5, 0.5, 0.5],'LineWidth',3.0,'linestyle',':');
    hold on
    line_IW_WOA23   = plot((1995:1:2004)',ones(length((1955:1:1964)'),1)*AMOC_time_26N_max_WOA_005_LOW(5,1));    
    set(line_IW_WOA23,'color',[0.5, 0.5, 0.5],'LineWidth',3.0,'linestyle',':');
    hold on
    line_IW_WOA23   = plot((2005:1:2014)',ones(length((1965:1:1974)'),1)*AMOC_time_26N_max_WOA_005_LOW(6,1));    
    set(line_IW_WOA23,'color',[0.5, 0.5, 0.5],'LineWidth',3.0,'linestyle',':');
    % #####################################################################
    % #####################################################################

    
    % #####################################################################
    % #####################################################################
    % AMOC 26N Max, 15-Year Running Mean
    % IAPv4.2
    hold on
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(:,2),2),'movmean', 15)'; 
    line_IW_IAPv42    = plot(time_ann_IAP,AMOC_time0);    
    set(line_IW_IAPv42,'color',[0.850, 0.325, 0.098],'LineWidth',2.0,'linestyle',':');
    clear AMOC_time0 

    % SIO Argo
    hold on
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(65:end,3),2),'movmean', 15)'; 
    line_IW_RG18      = plot(time_ann_IAP(65:end,1),AMOC_time0);    
    set(line_IW_RG18,'color',[0.2, 0.8, 0.2],'LineWidth',2.0,'linestyle',':');
    clear AMOC_time0 
    
    % ISH
    hold on
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(16:end,4),2),'movmean', 15)'; 
    line_IW_Ishii     = plot(time_ann_IAP(16:end,1),AMOC_time0);    
    set(line_IW_Ishii,'color',[0    , 0.447, 0.741],'LineWidth',2.0,'linestyle','--');
    clear AMOC_time0 
    
    % EN4
    hold on
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(:,5),2),'movmean',  15)'; 
    line_IW_EN4       = plot(time_ann_IAP,AMOC_time0);    
    set(line_IW_EN4,'color',[0.929, 0.694, 0.125],'LineWidth',2.0,'linestyle',':');
    clear AMOC_time0 
    
    % Ensemble Mean
    % AMOC 26N Max, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N      = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',7.5,'linestyle',':');
    clear AMOC_time0 
    hold on
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N      = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',1.0,'linestyle','-');
    clear AMOC_time0 
    hold on
    
    % AMOC 26N Max by air-sea fluxes
    AMOC_time_26N_decomp_F(:,1) = NaN; % remove IAPv4
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp_F(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_F    = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_F,'color',[0    , 0.447, 0.741],'LineWidth',5.0,'linestyle',':');
    clear AMOC_time0 
    hold on
    AMOC_time_26N_decomp_F(:,1) = NaN; % remove IAPv4
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp_F(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_F    = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_F,'color',[0    , 0.447, 0.741],'LineWidth',1.0,'linestyle','-');
    clear AMOC_time0 
    hold on
    
    % AMOC 26N Max by volume change 
    AMOC_time_26N_decomp_dM(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_dM       = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_dM,'color',[0.929, 0.694, 0.125],'LineWidth',5.0,'linestyle',':');
    clear AMOC_time0 
    hold on
    AMOC_time_26N_decomp_dM(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_dM       = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_dM,'color',[0.929, 0.694, 0.125],'LineWidth',1.0,'linestyle','-');
    clear AMOC_time0 
    hold on

    % AMOC 26N Max by mesoscale and vertical mixing
    AMOC_time_26N_decomp_V(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_N(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_26N_decomp_V(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_V        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_V,'color',[0.2, 0.6, 0.2],'LineWidth',5.0,'linestyle',':');
    clear AMOC_time0 
    hold on
    AMOC_time_26N_decomp_V(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_N(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_26N_decomp_V(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_V        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_V,'color',[0.2, 0.6, 0.2],'LineWidth',1.0,'linestyle','-');
    clear AMOC_time0 
    hold on
    
    % AMOC 26N Max by mesoscale and vertical mixing, and volume tendency
    AMOC_time_26N_decomp_N (:,1) = NaN; % remove IAPv4
    AMOC_time_26N_decomp_V (:,1) = NaN; % remove IAPv4
    AMOC_time_26N_decomp_dM(:,1) = NaN; % remove IAPv4
    AMOC_time0                   = smoothdata(nanmean(AMOC_time_26N_decomp_N(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_26N_decomp_V(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_26N_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_MV              = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_MV,'color',[0.6, 0.6, 0.6],'LineWidth',4.5,'linestyle','-.');
    clear AMOC_time0 
    hold on
    % #####################################################################
    % #####################################################################
    

    % #####################################################################
    % #####################################################################
    % Hydrographic Sections at 25N, Kanzow at al. (2010)
    % Maximum streamfunction
    hold on
    line_25Nmax_1957=plot((1957+ 9/12)',20.1,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1957,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on   
    line_25Nmax_1981=plot((1981+ 7/12)',17.3,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1981,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_1992=plot((1992+ 6/12)',18.6,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1992,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_1998=plot((1998+ 1/12)',18.1,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1998,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_2004=plot((2004+ 3/12)',17.5,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_2004,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    % #####################################################################  
    % #####################################################################

    % #####################################################################
    ax1  = gca; 
    set(ax1,'XLim',[1955 1975], ...
            'XTick',1955:20:1975, ...
            'XTickLabel',{'1955','1975'}, ...
            'YLim',[0 25.2], ...
            'YTick',0:3:25, ...
            'YTickLabel',{'0','3','6','9','12','15','18','21','24'}, ...
            'FontSize',22);
        
    ylabel(ax1,'[ Sv ]','color','k','fontsize',22) 
    grid(  ax1,'off')
% #########################################################################


% #########################################################################
% AMOC at 26N and decomposition
subplot('position',pos{132})

    % #####################################################################
    % #####################################################################
    % Annual Mean Streamfunction
    % AMOC at 26N,              Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_main                 = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; % Max at 26N
    line_ESM_26N              = plot(time_ann_IAP,AMOC_main);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',6.5,'linestyle','-');
    clear AMOC_main AMOC_edge
    % #####################################################################
    % #####################################################################
    
    % #####################################################################
    % Patching of STD of AMOC at 26N
    % AMOC at 26N, Ensemble Mean, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN; % Remove IAPv4
    % STD of 15-Year running mean AMOC ESM
    for k = 1: size(AMOC_time_26N_decomp,2)
        AMOC_time_15_yr(:,k) = runmean(AMOC_time_26N_decomp(:,k),7);
    end 
    AMOC_time_15_yr(65:end,3) = runmean(AMOC_time_26N_decomp(65:end,3),7);
    AMOC_time_15_yr(16: 84,4) = runmean(AMOC_time_26N_decomp(16: 84,4),7);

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
    % Pacthing of 1*STD
    AMOC_time_ESM_std(:,1)=nanmean(AMOC_time_15_yr(:,:),2) + runmean(AMOC_time_std,0);
    AMOC_time_ESM_std(:,2)=nanmean(AMOC_time_15_yr(:,:),2) - runmean(AMOC_time_std,0);
    clear AMOC_time_std AMOC_time_15_yr
    hp1=patch([time_ann_IAP(9:end-6,1)' fliplr(time_ann_IAP(9:end-6,1)')],[AMOC_time_ESM_std(9:end-6,2)' fliplr(AMOC_time_ESM_std(9:end-6,1)')],'b');
    set(hp1,'facecolor',[0.5, 0.8, 0.85],'edgecolor','none','FaceAlpha',0.6)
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
    % 60-Month Running Mean
    cd('/Users/**/9_AMOC_53N_OSNAP/')
    MOC_OSNAP_Mon          = ncread('OSNAP_MOC_MHT_MFT_TimeSeries_201408_202207_2025.nc','MOC_ALL');
    tme_OSNAP              = (2014+7/12:1/12:2022+6/12)';
    MOC_OSNAP_Mon          = smoothdata(MOC_OSNAP_Mon(:,1),'movmean',60); % 5-Year Running Mean
    MOC_OSNAP_Mon(1:30,1)=NaN;
    MOC_OSNAP_Mon(end-30:end,1)=NaN;
    hold on
    line_OSNAP             = plot(tme_OSNAP,MOC_OSNAP_Mon);
    set(line_OSNAP,'color',[0.9, 0.8, 0.2],'LineWidth',  4.5,'linestyle','-');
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
    AMOC_FW2015(     1: 30,1) = NaN;
    AMOC_FW2015(end-29:end,1) = NaN;
    line_FW2015               = plot(tme_AMOC_FW2015,AMOC_FW2015);
    set(line_FW2015,'color',    [0.694, 0.384, 0.856],'LineWidth',  5.0,'linestyle','-');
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
    amoc_sigma_mon_60Mon(     1: 30,1) = NaN;
    amoc_sigma_mon_60Mon(end-29:end,1) = NaN;
    line_RAPID             = plot(tme_RAPID_10day(2:3:end-2,1),amoc_sigma_mon_60Mon);
    set(line_RAPID,    'color',[0.1, 0.1, 0.1],'LineWidth',  4.0,'linestyle','-'); 
    % #####################################################################
    % #####################################################################
    
    
    % #####################################################################
    % #####################################################################
    % AMOC 26N, from WOA2023
    hold on
    line_IW_WOA23   = plot((1975:1:1984)',ones(length((1975:1:1984)'),1)*AMOC_time_26N_max_WOA_005_LOW(3,1));    
    set(line_IW_WOA23,'color',[0.5, 0.5, 0.5],'LineWidth',3.0,'linestyle',':');
    hold on
    line_IW_WOA23   = plot((1985:1:1994)',ones(length((1985:1:1994)'),1)*AMOC_time_26N_max_WOA_005_LOW(4,1));    
    set(line_IW_WOA23,'color',[0.5, 0.5, 0.5],'LineWidth',3.0,'linestyle',':');
    hold on
    line_IW_WOA23   = plot((1995:1:2004)',ones(length((1955:1:1964)'),1)*AMOC_time_26N_max_WOA_005_LOW(5,1));    
    set(line_IW_WOA23,'color',[0.5, 0.5, 0.5],'LineWidth',3.0,'linestyle',':');
    hold on
    line_IW_WOA23   = plot((2005:1:2014)',ones(length((1965:1:1974)'),1)*AMOC_time_26N_max_WOA_005_LOW(6,1));    
    set(line_IW_WOA23,'color',[0.5, 0.5, 0.5],'LineWidth',3.0,'linestyle',':');
    % #####################################################################
    % #####################################################################

    
    % #####################################################################
    % #####################################################################
    % AMOC 26N Max, 15-Year Running Mean
    % IAPv4.2
    hold on
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(:,2),2),'movmean', 15)'; 
    line_IW_IAPv42    = plot(time_ann_IAP,AMOC_time0);    
    set(line_IW_IAPv42,'color',[0.850, 0.325, 0.098],'LineWidth',2.0,'linestyle','-');
    clear AMOC_time0 

    % SIO Argo
    hold on
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(65:end,3),2),'movmean', 15)'; 
    line_IW_RG18      = plot(time_ann_IAP(65:end,1),AMOC_time0);    
    set(line_IW_RG18,'color',[0.2, 0.8, 0.2],'LineWidth',2.0,'linestyle','-');
    clear AMOC_time0 
    
    % ISH
    hold on
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(16:end,4),2),'movmean', 15)'; 
    line_IW_Ishii     = plot(time_ann_IAP(16:end,1),AMOC_time0);    
    set(line_IW_Ishii,'color',[0    , 0.447, 0.741],'LineWidth',2.0,'linestyle','-');
    clear AMOC_time0 
    
    % EN4
    hold on
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(:,5),2),'movmean',  15)'; 
    line_IW_EN4       = plot(time_ann_IAP,AMOC_time0);    
    set(line_IW_EN4,'color',[0.929, 0.694, 0.125],'LineWidth',2.0,'linestyle','-');
    clear AMOC_time0 
    
    % Ensemble Mean
    % AMOC 26N Max, 15-Year Running Mean
    AMOC_time_26N_decomp(:,1) = NaN; % remove IAPv4
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N      = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N,'color',[0.850, 0.325, 0.098],'LineWidth',7.5,'linestyle','-');
    clear AMOC_time0 
    hold on
    
    % AMOC 26N Max by air-sea fluxes
    AMOC_time_26N_decomp_F(:,1) = NaN; % remove IAPv4
    AMOC_time0        = smoothdata(nanmean(AMOC_time_26N_decomp_F(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_F    = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_F,'color',[0    , 0.447, 0.741],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 
    hold on

    % AMOC 26N Max by volume change 
    AMOC_time_26N_decomp_dM(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_dM       = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_dM,'color',[0.929, 0.694, 0.125],'LineWidth',4.5,'linestyle','-');
    clear AMOC_time0 
    hold on

    % AMOC 26N Max by mesoscale and vertical mixing
    AMOC_time_26N_decomp_V(:,1) = NaN; % remove IAPv4
    AMOC_time0            = smoothdata(nanmean(AMOC_time_26N_decomp_N(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_26N_decomp_V(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_V        = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_V,'color',[0.2, 0.6, 0.2],'LineWidth',5.0,'linestyle','-');
    clear AMOC_time0 
    hold on
    
    % AMOC 26N Max by mesoscale and vertical mixing, and volume tendency
    AMOC_time_26N_decomp_N (:,1) = NaN; % remove IAPv4
    AMOC_time_26N_decomp_V (:,1) = NaN; % remove IAPv4
    AMOC_time_26N_decomp_dM(:,1) = NaN; % remove IAPv4
    AMOC_time0                   = smoothdata(nanmean(AMOC_time_26N_decomp_N(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_26N_decomp_V(:,1:5),2),'movmean', 15)' + smoothdata(nanmean(AMOC_time_26N_decomp_dM(:,1:5),2),'movmean', 15)'; 
    line_ESM_26N_MV              = plot(time_ann_IAP,AMOC_time0);                 
    set(line_ESM_26N_MV,'color',[0.6, 0.6, 0.6],'LineWidth',4.5,'linestyle','-.');
    clear AMOC_time0 
    hold on
    % #####################################################################
    % #####################################################################

    
    % #####################################################################
    % #####################################################################
    % Hydrographic Sections at 25N, Kanzow at al. (2010)
    % Maximum streamfunction
    hold on
    line_25Nmax_1957=plot((1957+ 9/12)',20.1,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1957,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on   
    line_25Nmax_1981=plot((1981+ 7/12)',17.3,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1981,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_1992=plot((1992+ 6/12)',18.6,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1992,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_1998=plot((1998+ 1/12)',18.1,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_1998,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    hold on
    line_25Nmax_2004=plot((2004+ 3/12)',17.5,'^','MarkerSize',18,'MarkerFaceColor', [0.494, 0.184, 0.556], 'MarkerEdgeColor', [0.494, 0.184, 0.556]);
    set(line_25Nmax_2004,'color',[0.494, 0.184, 0.556], 'LineWidth', 3.5);
    % #####################################################################  
    % #####################################################################
    
    % #####################################################################
    ax1  = gca; 
    leg1 = legend(ax1,[line_ESM_26N line_IW_IAPv42 line_IW_RG18 line_IW_Ishii line_IW_EN4 line_IW_WOA23 line_RAPID line_OSNAP line_FW2015 line_25N_2004 line_25Nmax_1957], ...
                  'AMOC 26\circN',...
                  'IAP',...
                  'Argo ',...
                  'Ishii',...
                  'EN4',...
                  'WOA 2023',...
                  'RAPID 26\circN array',...
                  'OSNAP subpolar array',...
                  'Satellite altimetry',...
                  'Hydrographic at 25\circN',...
                  'Max. streamf. at 25\circN',...
                  'Location','northeast','FontSize',14,'Orientation','vertical','NumColumns',2);
    legend(ax1,'boxoff')
    set(leg1,'FontSize',15)
    
    ax2  = axes('Position',get(ax1,'Position'), ...
               'Color','none','XColor','none','YColor','none', ...
               'HitTest','off','PickableParts','none');  % not interactive
    leg2 = legend(ax2,[line_ESM_26N_F line_ESM_26N_V line_ESM_26N_dM line_ESM_26N_MV], ...
                  'Air-sea fluxes',....
                  'Meso. and vertical mixing',...
                  'Volume tendency',...
                  'Mixing and vol. tend.',...
                  'Location','east','FontSize',14,'Orientation','vertical');
    title( leg2,'AMOC at 26\circN decomp.','fontsize',15','color',[0.850, 0.325, 0.098])
    legend(ax2,'boxoff')
    set(leg2,'FontSize',15)

    
    set(leg2,'Position',[ixs+2.8*ixw+1.5*ixd iys+0.34*iyw 0.0*ixw 0.0*iyw]) 
    % #####################################################################


    set(ax1,'XLim',[1975 2025.1], ...
            'XTick',1975:10:2025, ...
            'XTickLabel',{[],'1985','1995','2005','2015','2025'}, ...
            'YLim',[0 25.2], ...
            'YTick',0:3:25, ...
            'YTickLabel',[], ...
            'FontSize',22);
        
    xlabel(ax1,' Year                   ','color','k','fontsize',22) 
    title( ax1,'c. AMOC variability and components               ','color','k','fontsize',24)
    grid(  ax1,'off')
% #########################################################################

    
% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction/')
% #########################################################################
% #########################################################################


