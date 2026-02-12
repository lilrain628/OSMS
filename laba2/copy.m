TxPowerBS = 46;     
FeederLoss = 2.9;    
AntGainBS = 21;      
MIMOGain = 3;         
IM = 1;              
PenetrationM = 15;   
NF_UE = 6;          
ReqSINR_DL = 2;     
BW_DL = 20e6;      
freq_GHz = 1.8;    
freq_MHz = freq_GHz*1000;

temps_C = linspace(-100, 100, 100); 
temps_K = temps_C + 273.15;         
heights_m = linspace(5, 60, 50);    

k = 1.38e-23;

[H, T] = meshgrid(heights_m, temps_K);
[~, T_C] = meshgrid(heights_m, temps_C);

Noise_W =k .*T .*BW_DL;
Noise_dBm = 10*log10(Noise_W / 1e-3);
RxSens_UE_T = NF_UE + Noise_dBm + ReqSINR_DL;
MAPL_DL_T = TxPowerBS - FeederLoss + AntGainBS + MIMOGain - IM - PenetrationM - RxSens_UE_T;

d_km_T = 10.^((MAPL_DL_T - 32.44 - 20*log10(freq_MHz))/20);
d_m_T = d_km_T * 1000;

Y = repmat(d_m_T(:,1), 1, size(H,2));

figure;
surf(H, Y, T_C, 'EdgeColor','none');
xlabel('Высота BS, м');
ylabel('Cell range DL,м');
zlabel('Температура, C');
title('радус действия БС модели FSPM от температуры');
colormap turbo;

grid on;
view(40,28);
