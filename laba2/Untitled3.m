TxPowerBS = 46; %мощность передатчика dBm
sectors_per_BS = 3;%число секторов на одной BS
TxPowerUE = 24;% Мощность передатчика пользовательского терминала UE dBm
AntGainBS = 21;%Коэффициент усиления антенны BS dBi
PenetrationM = 15;%Запас мощности сигнала на проникновения сквозь стены dB
IM = 1;%Запас мощности сигнала на интерференцию dB
freq_GHz = 1.8;%Диапазон частот GHz
freq_MHz = freq_GHz*1000;
BW_UL = 10e6;%Полоса частот в UL Hz
BW_DL = 20e6;%Полоса частот в DL Hz
NF_BS = 2.4;%Коэффициент шума приемника BS dB
NF_UE = 6.0;%Коэффициент шума приемника пользователя dB
ReqSINR_DL = 2.0;%Требуемое отношение SINR для DL dB
ReqSINR_UL = 4.0;%Требуемое отношение SINR для UL dB
MIMOGain = 3.0; %dB
area_total_km2 = 100;%Площадь территории, на которой требуется спроектировать сеть
area_indoor_km2 = 4;%Площадь торговых и бизнес центров, где требуется спроектировать сеть на базе микро- и фемтосот
area_macro_km2 = area_total_km2 - area_indoor_km2;
FeederLoss = 2 + 0.4 + 0.5; % dB фидер + МШУ + джампер
h_BS = 30;%высота БС m 
h_MS = 1.75;%высота пользователя m 
c= 3*10^8;

Thermal_UL= -174+10*log10(BW_UL); 
Thermal_DL= -174+10*log10(BW_DL);   

RxSens_BS= NF_BS+Thermal_UL+ReqSINR_UL;  
RxSens_UE= NF_UE+Thermal_DL+ReqSINR_DL;  

MAPL_UL = TxPowerUE-FeederLoss+AntGainBS+MIMOGain-IM-PenetrationM -RxSens_BS;
MAPL_DL = TxPowerBS-FeederLoss+AntGainBS+MIMOGain-IM-PenetrationM- RxSens_UE;

fprintf('Thermal UL: %.2f dBm;  RxSens BS: %.2f dBm  MAPL_UL = %.2f dB\n', Thermal_UL, RxSens_BS,MAPL_UL);
fprintf('Thermal DL: %.2f dBm;  RxSens UE: %.2f dBm  MAPL_DL = %.2f dB\n', Thermal_DL,RxSens_UE, MAPL_DL);

fspl = @(d) 20*log10(4*pi*d*(freq_GHz*1e9)/c);
% Модель UMiNLOS (Urban Micro Non-Line-of-Sight) 
PL_UMiNLOS = @(d) (26*log10(freq_GHz) + 22.7 + 36.7*log10(max(d,1))); % d in meters

%модель COST231-Hata (urban variant)
a_h = @(h_ms) 3.2*(log10(11.75*h_ms)).^2 - 4.97;
s_coeff = @(f_mhz, d_km) (44.9 - 6.55*log10(f_mhz)).*ones(size(d_km)); 
PL_COST231 = @(d) arrayfun(@(dm) (46.3 + 33.9*log10(freq_MHz) - 13.82*log10(h_BS) - a_h(h_MS) + s_coeff(freq_MHz, max(dm/1000,0.001)) .* log10(max(dm/1000,0.001)) ), d);

% Walfish-Ikegami (LOS approx used in graph)
PL_WI_LOS = @(d) (42.6 + 20*log10(freq_MHz) + 26*log10(max(d/1000,1e-6)));


d1 = linspace(1,999,500);
d2 = linspace(1000,300000,2000);
d = [d1 d2];

PL_fs = fspl(d);
PL_umi = PL_UMiNLOS(d);
PL_cost = PL_COST231(d);
PL_wi = PL_WI_LOS(d);

% COST231
find_radius_cost = @(mapl) fzero(@(rk) (46.3 + 33.9*log10(freq_MHz) - 13.82*log10(h_BS) - a_h(h_MS) +s_coeff(freq_MHz, rk) .* log10(max(rk,1e-6)) - mapl), 1.0); % начальное приближение 1 km

% UMiNLOS
find_radius_umi = @(mapl) fzero(@(dm) (26*log10(freq_GHz) + 22.7 + 36.7*log10(max(dm,1)) - mapl), 50);

r_cost_ul_km = find_radius_cost(MAPL_UL);
r_cost_dl_km = find_radius_cost(MAPL_DL);
r_cost_ul_m = r_cost_ul_km*1000;
r_cost_dl_m = r_cost_dl_km*1000;

r_umi_ul_m = find_radius_umi(MAPL_UL);
r_umi_dl_m = find_radius_umi(MAPL_DL);

fprintf('COST231 radius UL: %.1f m ,DL: %.1f m\n', r_cost_ul_m,r_cost_dl_m);
fprintf('UMiNLOS radius UL: %.1f m ,DL: %.1f m \n\n', r_umi_ul_m,  r_umi_dl_m);

radius_macro_m = min([r_cost_ul_m, r_cost_dl_m]);
radius_micro_m = min([r_umi_ul_m, r_umi_dl_m]);

site_area = @(R) (1.95 * (R.^2)) / 1e6; 

area_per_macro_km2 = site_area(radius_macro_m);
area_per_micro_km2 = site_area(radius_micro_m);

num_macro_sites = ceil(area_macro_km2 / area_per_macro_km2);
num_micro_sites = ceil(area_indoor_km2 / area_per_micro_km2);
total_sites = num_macro_sites + num_micro_sites;

fprintf('макро радиус (m): %.1f\n', radius_macro_m);
fprintf('площадь покрытия одной макроячейки km^2: %.6f\n', area_per_macro_km2);
fprintf('количество БС для %.1f km^2: %d\n\n', area_macro_km2, num_macro_sites);

fprintf('радиус микроячейки m: %.1f\n', radius_micro_m);
fprintf('площадь покрытия одной микроячейки km^2: %.6f\n', area_per_micro_km2);
fprintf('количество сайтов для микросот %.1f km^2): %d\n\n', area_indoor_km2, num_micro_sites);

fprintf('общее количество (macro + micro): %d\n', total_sites);

figure;
plot(d, PL_fs, 'b-', 'LineWidth', 1.5); hold on;
plot(d, PL_wi, 'r-', 'LineWidth', 1.5);

yline(MAPL_UL, 'k--', 'MAPL\_UL', 'LabelHorizontalAlignment','left');
yline(MAPL_DL, 'k:', 'MAPL\_DL', 'LabelHorizontalAlignment','left');

xlabel('расстояние, м');
ylabel('Path Loss, dB');
title('Free-space и Walfish-Ikegami');
legend({'Free-space','Walfish-Ikegami','MAPL\_UL','MAPL\_DL'}, 'Location', 'northwest');

grid on;
xlim([1 3000]);
ylim([0 max([PL_fs, PL_wi, MAPL_DL])+10]);

figure;
plot(d, PL_umi, 'b-', 'LineWidth', 1.5); hold on;
plot(d, PL_cost, 'r-', 'LineWidth', 1.5);

yline(MAPL_UL, 'k--', 'MAPL\_UL', 'LabelHorizontalAlignment','left');
yline(MAPL_DL, 'k:', 'MAPL\_DL', 'LabelHorizontalAlignment','left');

xlabel('расстояние, м');
ylabel('Path Loss, dB');
title('UMiNLOS и COST231-Hata');
legend({'UMiNLOS','COST231-Hata','MAPL\_UL','MAPL\_DL'}, 'Location', 'northwest');

grid on;
xlim([1 300000]);
ylim([0 max([PL_umi, PL_cost, MAPL_DL])+10]);

