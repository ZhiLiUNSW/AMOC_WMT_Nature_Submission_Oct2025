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
%% EXTENDED DATA FIGURE 3
clc;clear;

% #########################################################################
% #########################################################################
% AMOC Streamfunction in density space
cd('/Users/**/8_AMOC_Streamfunction/')
load plot_AMOC_Streamfunction_V4_Ensemble_Observations_AMOC-IW_Cells_v2_3_AMOC_Decomposition_005Bin.mat
clear AMOC*_dM_* AMOC*_F_* AMOC*_N_* AMOC*_V_*

% AMOC Streamfunction converted in depth space
cd('/Users/**/8_AMOC_Streamfunction_0_Depth_Space/')
load('cal_AMOC_Z_Streamfunction_V4_ESM_Observations_Z_Convt_ESM.mat','AMOCyz_ESM_005_map','lat_IAP','dep_gamma','time_ann_IAP')
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################
   figure('Color',[1 1 1]);  %create a new figure of white color background
   ixs = 0.045; ixe = 0.02;  ixd = 0.11; ixw = (1-ixs-ixe-1*ixd)/2;
   iys = 0.120; iye = 0.12;  iyd = 0.12; iyw = (1-iys-iye-1*iyd)/2;

   pos{11}  = [ixs          iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   pos{21}  = [ixs+ixw+ixd  iys+1*iyw+1*iyd   ixw 1.0*iyw]; 
   pos{31}  = [ixs          iys+0*iyw+0*iyd   ixw 2.0*iyw+1*iyd]; 
   pos{41}  = [ixs+ixw+ixd  iys+0*iyw+0*iyd   ixw 2.0*iyw+1*iyd]; 
% ######################################################################### 
    clear color color0 
    color0=cbrewer('div', 'RdBu', 40,'pchip');
    color0=color0(size(color0,1):-1:1,:);
% #########################################################################


% #########################################################################
% #########################################################################
% ATL BASIN DENSITY [min max] FROM IAPv4.2
% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction_0_Depth_Space/')
load(['cal_AMOC_Z_Streamfunction_V4_ESM_Observations_Z_Convt_2_IAPv42_Annual_Gam_19402023.mat'],...
      'gamma_lat_minmax_ann','dep_IAP','lon_IAP','lat_IAP','time_ann')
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
AMOCyg_ESM_005_SO              = AMOCyg_ESM_005;
AMOCyz_ESM_005_map_SO          = AMOCyz_ESM_005_map;
AMOCyg_ESM_005    (:,1:55,:)   = NaN;
AMOCyz_ESM_005_map(:,1:55,:,:) = NaN;
% #########################################################################
% #########################################################################


% #########################################################################
% #########################################################################
pos{311}  = [ixs          iys+1.0*iyw+1.0*iyd   ixw 1.0*iyw+0.0*iyd]; 
pos{312}  = [ixs          iys+0.0*iyw+0.0*iyd   ixw 1.0*iyw+1.0*iyd]; 
subplot('position',pos{311})
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,1:5),3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_ESM_005,3)));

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
      clabel(C012,h012,v012,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      
      % STMW Cell
      AMOCyg_ESM_005_NASTMW              = AMOCyg_ESM_005;
      AMOCyg_ESM_005_NASTMW(112:end,:,:) = NaN;
      hold on 
      [C02,h02] = contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005_NASTMW,3)./1e6,[10 10],'k-');
      set(h02,'color',[0.929, 0.694, 0.125],'linewidth',2.0);
      v02       = [];
      clabel(C02,h02,v02,'labelspacing',800,'fontsize',16,'color',[.2 .2 .2])   

      hold on 
      [C03,h03]=contour(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005,3)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      % ###################################################################
      
      % ###################################################################
      % Add an arrow annotation [x_start x_end] and [y_start y_end]
      % Subtropical Cell
      annotation('arrow', [ixs+0.22*ixw ixs+0.30*ixw], [iys+1.25*iyw+iyd iys+1.25*iyw+iyd],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',15);
      annotation('arrow', [ixs+0.57*ixw ixs+0.65*ixw], [iys+1.33*iyw+iyd iys+1.33*iyw+iyd],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',15);
      % Transformation from surafce water to subtropical water
      annotation('arrow', [ixs+0.65*ixw ixs+0.75*ixw], [iys+1.32*iyw+iyd iys+1.01*iyw+iyd],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20);

      % Equatorial Cell
      annotation('arrow', [ixs+0.45*ixw ixs+0.38*ixw], [iys+1.76*iyw+iyd iys+1.76*iyw+iyd],'Color', [0    , 0.447, 0.741], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20);
      annotation('arrow', [ixs+0.36*ixw ixs+0.43*ixw], [iys+1.48*iyw+iyd iys+1.48*iyw+iyd],'Color', [0    , 0.447, 0.741], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20);
      % ###################################################################  
      
 
      % ###################################################################
      % Add text on Subtropical and Subpolar Cells, and IW
      text(-11.5,23.10, 'Eq. Cell','fontsize',17,'FontWeight','normal');
      
      text( 11.0,24.25, 'Subtropical Cell','fontsize',17,'FontWeight','normal');
      % ###################################################################
       
      xlim([-60 70])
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
      title('a. AMOC streamfunction in density space','fontsize',26,'FontWeight','bold')
      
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
      imagesc(lat_IAP,dens_rag_005(1:end),nanmean(AMOCyg_ESM_005(:,:,1:5),3)./1e6,'AlphaData',~isnan(nanmean(AMOCyg_ESM_005,3)));
      
      % ###################################################################
      % ################################################################### 
      % Mark the mooring arrays
      dens_rag_01 = (21.1 :0.1: 28.9)';
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_IW_26N      = plot(26*ones(length(dens_rag_005(111:146))),dens_rag_005(111:146));
      set(line_IW_26N,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      hold on
      line_UP_26N_cir  = plot(26, dens_rag_005(111), '.','MarkerSize',20,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.9, 0.1, 0.1]);
      set(line_UP_26N_cir,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
      hold on
      line_UP_26N_tri  = plot(26, 28.35,             '^','MarkerSize',22,'MarkerFaceColor', [0.9, 0.1, 0.1], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 
      text(26+1,28.26, 'RAPID (26\circN)','fontsize',16,'FontWeight','normal'); 

      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_IW_53N      = plot(53*ones(length(dens_rag_005(111:146))),dens_rag_005(111:146));
      set(line_IW_53N,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      hold on 
      line_UP_53N_cir  = plot(53, dens_rag_005(111),'.','MarkerSize',20,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.301, 0.745, 0.933]);
      set(line_UP_53N_cir,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      hold on 
      line_UP_53N_tri  = plot(53, 28.35,            '^','MarkerSize',22,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      text(53+1,28.26, 'OSNAP','fontsize',16,'FontWeight','normal'); 

      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_IW_345S      = plot(-34.5*ones(length(dens_rag_005(111:146))),dens_rag_005(111:146));
      set(line_IW_345S,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      hold on 
      line_UP_345S_cir  = plot(-34.5,dens_rag_005(111),'.','MarkerSize',20,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.7, 0.2]);
      set(line_UP_345S_cir,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      hold on 
      line_UP_345S_tri  = plot(-34.5,28.35,            '^','MarkerSize',22,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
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

      % Intermediate-Deep Water Cell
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
      % Subpolar Cell from AAIW to NADW
      annotation('arrow', [ixs+0.20*ixw ixs+0.32*ixw], [iys+0.88*iyw iys+0.88*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 6,'HeadWidth', 20, 'HeadLength',20);
      annotation('arrow', [ixs+0.54*ixw ixs+0.66*ixw], [iys+0.87*iyw iys+0.87*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 6,'HeadWidth', 20, 'HeadLength',20);
     
      % Transformation from intermediate water to LSW
      annotation('arrow', [ixs+0.800*ixw ixs+0.895*ixw], [iys+0.85*iyw iys+0.60*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20);
      annotation('arrow', [ixs+0.910*ixw ixs+0.885*ixw], [iys+0.57*iyw iys+0.38*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 13, 'HeadLength',15);
 
      annotation('arrow', [ixs+0.32*ixw ixs+0.20*ixw], [iys+0.34*iyw iys+0.34*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 6,'HeadWidth', 20, 'HeadLength',20);
      annotation('arrow', [ixs+0.66*ixw ixs+0.54*ixw], [iys+0.35*iyw iys+0.35*iyw],'Color', [0.635, 0.078, 0.184], 'LineWidth', 6,'HeadWidth', 20, 'HeadLength',20);

      % Subtropical Cell
      annotation('arrow', [ixs+0.74*ixw ixs+0.65*ixw], [iys+0.75*iyw+iyd iys+0.75*iyw+iyd],'Color', [0.635, 0.078, 0.184], 'LineWidth', 4,'HeadWidth', 15, 'HeadLength',20,'linestyle','-');
      % ###################################################################  
      
 
      % ###################################################################
      % Add text on Subtropical and Subpolar Cells, and IW
      text( 23.0,26.20, 'STMW',            'fontsize',17,'FontWeight','normal');

      text(-34.0,27.13, 'SAMW and AAIW',   'fontsize',19,'FontWeight','normal');
      
      text( 27.5,27.85, 'LSW and NADW',    'fontsize',19,'FontWeight','normal'); 
      
      text(-58.8,26.90, 'Open boundary',   'fontsize',15,'FontWeight','bold', 'color',[0.929, 0.694, 0.125],'fontname','Helvetica')
      % ###################################################################
      
      
      
      xlim([-60 70])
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
  set(hBar21, 'Position', [ixs+1*ixw+0*ixd+0.008 iys+0.5*iyw+0*iyd 0.013 1.0*iyw+1*iyd]);
  set(hBar21,'ytick',-25:5:25,'yticklabel',{'<-25','<-20','-15','-10','-5','0','5','10','15','>20','>25'},'fontsize',21,'FontName','Arial','LineWidth',1.2,'TickLength',0.047);

  text(72.0,24.95, '[ Sv ]','fontsize',21,'FontWeight','normal');
% #########################################################################  
% #########################################################################
  

% #########################################################################
% #########################################################################
% Inset map in bottom right corner of bottom panel
% #########################################################################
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
        m_plot((lon_IAP(98,1):1:lon_IAP(164,1))',26.*ones(length((lon_IAP(98,1):1:lon_IAP(164,1))'),1),'color',[0.23, 0.23, 0.23],'linewidth',4.0,'linestyle',':');
        
        % SAMBA at 34.5S
        hold on 
        m_plot((lon_IAP(124,1):1:lon_IAP(206,1))',-34.5.*ones(length((lon_IAP(124,1):1:lon_IAP(206,1))'),1),'color',[0.23, 0.23, 0.23],'linewidth',4.0,'linestyle',':');
        
        % OSNAP Arrays between 50N and 60N
        cd('/Users/**/9_AMOC_53N_OSNAP/')
        loc_osnap_lon = ncread('OSNAP_moorings_position.nc','lon_sect');
        loc_osnap_lat = ncread('OSNAP_moorings_position.nc','lat_sect');
        for i = 1:length(loc_osnap_lon)-1
            hold on 
            m_plot([loc_osnap_lon(i) loc_osnap_lon(i+1)],[loc_osnap_lat(i) loc_osnap_lat(i+1)], 'color',[0.23, 0.23, 0.23], 'linewidth',4.0, 'linestyle','-');
        end
        clear i loc_osnap_lon loc_osnap_lat        
        % #################################################################
        m_text(-55, 15, 'ATL.','FontSize',14)
    % #####################################################################
% #########################################################################
% #########################################################################




% #########################################################################
% #########################################################################
% AMOC Streamfunction in Depth Coordinate
subplot('position',pos{41})      
    % Compute AMOC streamfunction mean
      % Define stretched vertical coordinate
      dep_stretch          = dep_gamma; 
      dep_stretch(1:150)   = 2 .* dep_gamma(1:150);         % stretch upper 1500 m
      dep_stretch(151:end) = linspace(3010,5995,length(dep_gamma)-150)';

      % Plot using pcolor (respects uneven grid)
      pcolor(lat_IAP,-dep_stretch,smooth2a(nanmean(nanmean(AMOCyz_ESM_005_map(:,:,65:84,1:5),4),3),4,2)./1e6)
      shading interp
      % ################################################################### 
      
      
      % ###################################################################
      % ################################################################### 
      % Mark the mooring arrays
      % ################################################################### 
      % RAPID 26N 0-6000 m / bottom
      hold on 
      line_IW_26N      = plot(26*ones(length((5:10:6000)')),-(5:10:6000)');
      set(line_IW_26N,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      text(27.0,-5880, 'RAPID (26\circN)','fontsize',16,'FontWeight','normal'); 
      hold on 
      line_UP_26N_tri  = plot(26,-6000,'^','MarkerSize',22,'MarkerFaceColor', [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_26N_tri,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5);      
      hold on
      line_UP_26N_cir  = plot(26,0,'.','MarkerSize',20,'MarkerFaceColor',     [0.9, 0.1, 0.1],       'MarkerEdgeColor', [0.9, 0.1, 0.1]);
      set(line_UP_26N_cir,'color',[0.9, 0.1, 0.1], 'LineWidth', 1.5); 

      % OSNAP 53N 0-6000 m / bottom
      hold on 
      line_IW_53N      = plot(53*ones(length((5:10:6000)')),-(5:10:6000)');
      set(line_IW_53N,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      text(54.0,-5880, 'OSNAP','fontsize',16,'FontWeight','normal'); 
      hold on 
      line_UP_53N_tri  = plot(53,-6000,'^','MarkerSize',22,'MarkerFaceColor', [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_53N_tri,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      hold on 
      line_UP_53N_cir  = plot(53,0,'.','MarkerSize',20,'MarkerFaceColor',     [0.301, 0.745, 0.933], 'MarkerEdgeColor', [0.301, 0.745, 0.933]);
      set(line_UP_53N_cir,'color',[0.301, 0.745, 0.933], 'LineWidth', 1.5); 
      
      % SAMBA 34.5S 0-6000 m / bottom
      hold on 
      line_IW_345S      = plot(-34.5*ones(length((5:10:6000)')),-(5:10:6000)');
      set(line_IW_345S,'linestyle','--','color',[0.4, 0.4, 0.4],'linewidth',2.0);
      text(-33.5,-5880, 'SAMBA (34.5\circS)','fontsize',16,'FontWeight','normal'); 
      hold on 
      line_UP_345S_tri  = plot(-34.5,-6000,'^','MarkerSize',22,'MarkerFaceColor', [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.2, 0.2]);
      set(line_UP_345S_tri,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      hold on 
      line_UP_345S_cir  = plot(-34.5,0,'.','MarkerSize',20,'MarkerFaceColor',     [0.2, 0.7, 0.2],   'MarkerEdgeColor', [0.2, 0.7, 0.2]);
      set(line_UP_345S_cir,'color',[0.2, 0.7, 0.2], 'LineWidth', 1.5);
      % ################################################################### 
      % ################################################################### 
      
      
     
      % ################################################################### 
      cd('/Users/**/8_AMOC_Streamfunction_0_Depth_Space/')
      load(['cal_AMOC_Z_Streamfunction_V4_ESM_Observations_Z_Convt_2_IAPv42_Annual_Gam_19402023.mat'],...
            'gamma_ATL_ann','dep_IAP','lat_IAP')
      gamma_ATL_ann = nanmean(gamma_ATL_ann(:,:,65:84),3);
      [lat_org,depth_org]  = meshgrid(lat_IAP, dep_IAP);
      [lat0,depth0]        = meshgrid(lat_IAP, (5:10:6000)');
      gamma_ATL_ann_map    = griddata(lat_org,depth_org,   gamma_ATL_ann(:,:)',lat0,depth0,'linear');
      clear lat_org depth_org lat0 depth0 gamma_ATL_ann
      
      load(['cal_AMOC_Z_Streamfunction_V4_ESM_Observations_Z_Convt_3_ISHII_Annual_Gam_19552023.mat'],...
            'gamma_ATL_ann','dep_Ishii','lat_Ishii')
      gamma_ATL_ann = nanmean(gamma_ATL_ann(:,:,50:69),3);
      [lat_org,depth_org]  = meshgrid(lat_Ishii, dep_Ishii);
      [lat0,depth0]        = meshgrid(lat_IAP, (5:10:6000)');
      gamma_ATL_ann_map(:,:,2)    = griddata(lat_org,depth_org,   gamma_ATL_ann(:,:)',lat0,depth0,'linear');
      clear lat_org depth_org lat0 depth0 gamma_ATL_ann
      gamma_ATL_ann_map = nanmean(gamma_ATL_ann_map,3);
      
      % Intermediate-Deep Water Cell[26.6 27.6]
      hold on
      [C21,h21]=contour(lat_IAP(:,1),-dep_stretch,gamma_ATL_ann_map,[26.6 26.6],'k-');
      set(h21,'color',[.2 .4 .6],'linewidth',1.5);
      v21=25.0:0.5:29.0;
      clabel(C21,h21,v21,'labelspacing',600,'fontsize',16,'color',[.4 .4 .4])    
      hold on
      [C21,h21]=contour(lat_IAP(:,1),-dep_stretch,gamma_ATL_ann_map,[27.6 27.6],'k-');
      set(h21,'color',[.2 .4 .6],'linewidth',1.5);
      v21=25.0:0.5:29.0;
      clabel(C21,h21,v21,'labelspacing',600,'fontsize',16,'color',[.4 .4 .4]) 
      
      % Intermediate-Deep Water Cell: Subpolar [27.6 28]
      hold on
      [C21,h21]=contour(lat_IAP(:,1),-dep_stretch,gamma_ATL_ann_map,[28.0 28.0],'k-');
      set(h21,'color',[.2 .4 .6],'linewidth',1.5);
      v21=25.0:0.5:29.0;
      clabel(C21,h21,v21,'labelspacing',600,'fontsize',16,'color',[.4 .4 .4]) 
      % ###################################################################
     
      
      % ###################################################################
      % Contours
      hold on 
      [C01,h01]=contour(lat_IAP,-dep_stretch(1:end),smooth2a(nanmean(nanmean(AMOCyz_ESM_005_map(:,:,65:84,:),4),3),3,2)./1e6,-20:10:-10,'k--');
      set(h01 ,'color',[.2 .4 .6],'linewidth',2.0);
      v01=-25:5:25;
      clabel(C01,h01,v01,'labelspacing',500,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      [C012,h012]=contour(lat_IAP,-dep_stretch(1:end),smooth2a(nanmean(nanmean(AMOCyz_ESM_005_map(:,:,65:84,:),4),3),3,2)./1e6,[-2 -2],'k--');
      set(h012,'color',[.2 .4 .6],'linewidth',2.5);
      v012= [];
      clabel(C012,h012,v012,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])   
      hold on 
      
      % AABW is clear in ISHII data
      [C012,h012]=contour(lat_IAP(1:30,1),-dep_stretch(1:end),smooth2a(nanmean(nanmean(AMOCyz_ESM_005_map(:,1:30,65:84,4),4),3),1,1)./1e6,[-1 -1],'k--');
      set(h012,'color',[0    , 0.447, 0.741],'linewidth',3.0);
      v012=-1;
      clabel(C012,h012,v012,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])  
      % AABW is clear in ISHII data
      [C012,h012]=contour(lat_IAP(1:75,1),-dep_stretch(1:end),smooth2a(nanmean(nanmean(AMOCyz_ESM_005_map(:,1:75,65:84,4),4),3),4,1)./1e6,[-2 -2],'k--');
      set(h012,'color',[0    , 0.447, 0.741],'linewidth',3.0);
      v012=-2;
      clabel(C012,h012,v012,'labelspacing',600,'fontsize',16,'color',[.2 .2 .2])  

      % Intermediate-Deep Water Cell: SO < 35S
      hold on 
      AMOCyz_ESM_005_map_z = nanmean(nanmean(AMOCyz_ESM_005_map_SO(:,:,65:84,:),4),3);
      AMOCyz_ESM_005_map_z  (gamma_ATL_ann_map <= 26.5) = NaN;
      [C_AAIW_cell,h_AAIW_cell]=contour(lat_IAP(1:70,1),-dep_stretch(1:end),smooth2a(AMOCyz_ESM_005_map_z(:,1:70),3,2)./1e6,[10 10],'k--');
      set(h_AAIW_cell,'color',[.8 .1 .1],'linewidth',3.5);
      v_AAIW_cell          = [];
      clabel(C_AAIW_cell,h_AAIW_cell,v_AAIW_cell,'labelspacing',1500,'fontsize',16,'color',[.2 .2 .2])  
      
      % Intermediate-Deep Water Cell
      hold on 
      AMOCyz_ESM_005_map_z = nanmean(nanmean(AMOCyz_ESM_005_map(:,:,65:84,:),4),3);
      AMOCyz_ESM_005_map_z  (gamma_ATL_ann_map <= 26.5) = NaN;
      [C_AAIW_cell,h_AAIW_cell]=contour(lat_IAP,-dep_stretch(1:end),smooth2a(AMOCyz_ESM_005_map_z,3,2)./1e6,[10 10],'k-');
      set(h_AAIW_cell,'color',[.8 .1 .1],'linewidth',4.5);
      v_AAIW_cell=-25:5:25;
      clabel(C_AAIW_cell,h_AAIW_cell,v_AAIW_cell,'labelspacing',1500,'fontsize',16,'color',[.2 .2 .2])  
      
      % STMW Cell
      hold on 
      AMOCyz_ESM_005_map_z = nanmean(nanmean(AMOCyz_ESM_005_map(:,:,65:84,:),4),3);
      AMOCyz_ESM_005_map_z  (gamma_ATL_ann_map > 26.6) = NaN;
      [C_STMW_cell,h_STMW_cell]=contour(lat_IAP,-dep_stretch(1:end),smooth2a(AMOCyz_ESM_005_map_z,3,2)./1e6,[10 10],'k-');
      set(h_STMW_cell,'color',[0.929, 0.694, 0.125],'linewidth',3.5);
      v_STMW_cell = [];
      clabel(C_STMW_cell,h_STMW_cell,v_STMW_cell,'labelspacing',1500,'fontsize',16,'color',[.2 .2 .2])  
            
      % Intermediate-Deep Water Cell
      hold on 
      [C03,h03]=contour(lat_IAP,-dep_stretch(1:end),smooth2a(nanmean(nanmean(AMOCyz_ESM_005_map(:,:,65:84,:),4),3),3,2)./1e6,[2 2],'k-');
      set(h03,'color',[.8 .3 .3],'linewidth',2.5);
      v03=2;
      clabel(C03,h03,v03,'labelspacing',4500,'fontsize',16,'color',[.2 .2 .2])  
      % ###################################################################
      
      
      % ###################################################################
      % Add text on Subtropical and Subpolar Cells, and IW
      text(- 6,  - 30, 'Eq. cell',       'fontsize',10,'FontWeight','normal');
      text( 20.0,-250, 'STMW',           'fontsize',16,'FontWeight','normal');
      text(-34.0,-350, 'STMW',           'fontsize',12,'FontWeight','normal');

      text(-47, - 300, 'SAMW and AAIW',  'fontsize',19,'FontWeight','normal','rotation',-70); 
            
      text( 17, -2500, 'LSW and NADW',   'fontsize',18,'FontWeight','normal'); 
            
      text( 55,  -130, 'LSW',            'fontsize',16,'FontWeight','normal'); 
      text(-69,  -100, 'CDW',            'fontsize',16,'FontWeight','normal'); 
      % ###################################################################   

      
      % ###################################################################  
      % Arrows for IW-DW Cell
      text(-36,  - 750,'>','fontsize',30,'Rotation',-  40,'color',[.2 .2 .2]);
      text(  0,  - 540,'>','fontsize',30,'Rotation',    0,'color',[.2 .2 .2]);      
      text( 48,  - 240,'>','fontsize',30,'Rotation',   10,'color',[.2 .2 .2]);
      text( 48.5,-1500,'>','fontsize',30,'Rotation',- 110,'color',[.2 .2 .2]);
      text(  0,  -2360,'>','fontsize',30,'Rotation',- 167,'color',[.2 .2 .2]);      
      text(-32,  -2830,'>','fontsize',30,'Rotation',- 180,'color',[.2 .2 .2]);
            
      text( 64.4,-1500,'>','fontsize',30,'Rotation',- 100,'color',[.2 .2 .2]);
      text(  0,  -4350,'>','fontsize',30,'Rotation',- 170,'color',[.2 .2 .2]);
      text(-32,  -4380,'>','fontsize',30,'Rotation',- 185,'color',[.2 .2 .2]);
      
      % Arrows for NA STMW Cell
      text( 22,  -  70,'>','fontsize',23,'Rotation',    0,'color',[.2 .2 .2]);
      text( 27,  - 440,'>','fontsize',23,'Rotation',- 180,'color',[.2 .2 .2]);
      % ################################################################### 
      
      
      % ################################################################### 
      % Density/depth with the max stremfunction
      cd('/Users/**/8_AMOC_Streamfunction/')
      load('plot_AMOC_Streamfunction_V4_Ensemble_Observations_AMOC-IW_Cells_v2_3_AMOC_Decomposition_005Bin_2_Density_of_MaxStrf.mat',...
           'AMOC_density_max_strf_ESM_20042023')
      for lat_num = 56 : 160%length(lat_IAP)
          if isnan(AMOC_density_max_strf_ESM_20042023(lat_num,2)) == 0 && sum(isnan(gamma_ATL_ann_map(:,lat_num))==0) >=1
              dep_max_strf(lat_num,1) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,2)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,2))));
              dep_max_strf(lat_num,2) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,1)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,1))));
              dep_max_strf(lat_num,3) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,3)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,3))));
              dep_max_strf(lat_num,4) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,4)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,4))));
              dep_max_strf(lat_num,5) = find(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,5)) == min(abs(gamma_ATL_ann_map(:,lat_num) - AMOC_density_max_strf_ESM_20042023(lat_num,5))));
              dep_max_strf(dep_max_strf==0) = NaN;
              dep_max_strf = round(nanmean(dep_max_strf(:,1),2));
              hold on  
              line_max_strf =plot(lat_IAP(lat_num),-dep_stretch(dep_max_strf(lat_num,1),1),'-+','MarkerSize',10);
              set(line_max_strf,'color',[.6 .6 .6], 'LineWidth', 2.0);
          end
      end
      clear lat_num AMOC_density_max_strf_ESM_20042023 dep_max_strf
      % ################################################################### 
      

      % ################################################################### 
      % Un-closed south of 34.5S ##########################################
        text(-67,-4000,'  Open boundary  ','fontsize',15,'color',[0.929, 0.694, 0.125],'FontWeight','bold','fontname','Helvetica')
        text(-67,-4200,'Budget not closed','fontsize',15,'color',[0.929, 0.694, 0.125],'FontWeight','bold','fontname','Helvetica')
      % Arrow with two head at both end and text between
        a3 = annotation('doublearrow',[ixs+1.00*ixw+ixd ixs+1.255*ixw+ixd], [iys+0.75*iyw iys+0.75*iyw]);
        a3.LineStyle='-';
        a3.LineWidth=1.0;
        a3.Color=[0.929, 0.694, 0.125];
      % ################################################################### 

      
      % ################################################################### 
      xlim([-70 70])
      set(gca,'XTick',-80:20:80)
      set(gca,'XTickLabel',{'80\circS','60\circS','40\circS','20\circS','0','20\circN','40\circN','60\circN'},'FontSize',22)
      
      ylim([-6000 0])
      % Real Y-Ticks are: dep_gamma(1:25:151); dep_gamma(151): ((5995-1505)./300).*50: dep_gamma(end)
      set(gca,'YTick',-6000:500:0) 
      set(gca,'YTickLabel',{'6000','5250','4500','3750','3000','2250','1500','1250','1000','750','500','250','0'},'FontSize',22)
           
      set(gca,'tickdir','in','box','on')
      grid off

      clear color color0 
      color0=cbrewer('div', 'RdBu', 40,'pchip');
      color0=color0(size(color0,1):-1:1,:);
      
      colormap(gca,color0)
      caxis([-20 20]);  
      ylabel('Depth [ m ]','color','k','fontsize',22) % left y-axis
      xlabel(' Latitude ','color','k','fontsize',22) 
      title('b. AMOC streamfunction in depth space','fontsize',26,'FontWeight','bold')

% #########################################################################
% #########################################################################
    

% #########################################################################
cd('/Users/**/8_AMOC_Streamfunction_0_Depth_Space/')
% #########################################################################
% #########################################################################


