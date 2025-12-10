close all; clear; clc;

%% Ввод
user_fullname = input('Введите имя и фамилию латиницей: ', 's');
N = input('Введите число отсчётов на бит N (например, 10): ');
fs = 1000; fprintf('fs = %d Гц\n', fs);

M = 7;  
gen = [1 1 0 1 1 1 1 0];

gold_str = '1101110101000010010110011111000';
gold_bits = arrayfun(@(c) str2double(c), gold_str);

Glen = length(gold_bits);

offset_choice = input('Введите смещение вставки  0 - 2N(L+M+G)): ');
sigma = input('Введите σ шума (например, 0.1-0.5): ');

%% ASCII кодирование 
name_chars = uint8(user_fullname);
fprintf('%d', name_chars);
L = length(name_chars) * 8;
data_bits = zeros(1, L);
idx = 1;

for k = 1:length(name_chars)
    ascii_val = name_chars(k);
    for b = 7:-1:0
        data_bits(idx) = bitget(ascii_val, b+1);
        idx = idx + 1;
    end
end
fprintf('\n');
fprintf('%d', data_bits);
figure; stem(data_bits,'filled'); title('ASCII bits');

%% CRC
crc_bits = compute_crc(data_bits, gen);
fprintf('\nCRC = '); disp(crc_bits);

data_with_crc = [data_bits crc_bits];

%% Добавление Gold
tx_bits = [gold_bits data_with_crc];
total_bits_len = length(tx_bits);

figure; stem(tx_bits,'filled'); title('Код Голда+данные+CRC');

%% Формирование отсчётов 
samples_per_symbol = N;
sig_samples = repelem(tx_bits, samples_per_symbol);

figure; plot(sig_samples(1:200),'LineWidth',1.2); title('Tx временные отсчеты');

%% п.6 нулевой массив длиной 2хNx(L+M+G)
Signal_len = 2 * samples_per_symbol * total_bits_len;
Signal = zeros(1, Signal_len);

max_offset = Signal_len - length(sig_samples);
offset_choice = max(0, min(offset_choice, max_offset));

Signal(offset_choice+1 : offset_choice+length(sig_samples)) = sig_samples;

figure; plot(Signal(1:500),'LineWidth',1.2); title('Signal с задержкой',offset_choice);

%% п.7 Добавление шума
noise = sigma .* randn(1, Signal_len);
rx_signal = Signal + noise;

figure; plot(rx_signal(1:500),'LineWidth',1.2); title('Rx noisy signal');

%%  Корреляция 
gold_upsampled = repelem(gold_bits, samples_per_symbol);
conv_result = conv(rx_signal, fliplr(gold_upsampled));
[~, peak_idx] = max(conv_result);

sync_end = peak_idx;
sync_start = sync_end - length(gold_upsampled) + 1;

fprintf('\nSync start = %d\n', sync_start);
figure;
plot(conv_result, 'LineWidth', 1.2);
hold on;
plot(peak_idx, conv_result(peak_idx), 'ro', 'MarkerSize', 10, 'LineWidth', 2);
xlabel('Отсчёт');
ylabel('Амплитуда корреляции');
title('Результат корреляции с Gold кодом');
legend('Корреляция', 'Пик');
grid on;

%% Обрезка после синхронизации
aligned_signal = rx_signal(sync_start:end);
needed_samples = samples_per_symbol * total_bits_len;
aligned_signal = aligned_signal(1:needed_samples);

%% Демодуляция 
num_symbols_est = floor(length(aligned_signal)/samples_per_symbol);
received_bits = zeros(1, num_symbols_est);
P = 0.5;
for i = 1:num_symbols_est
    segment = aligned_signal((i-1)*samples_per_symbol + 1 : i*samples_per_symbol);
    received_bits(i) = mean(segment) >= P;
end

figure; stem(received_bits,'filled'); title('Received bits');

%% Удаление Gold
received_after_sync = received_bits(Glen+1:end);

%%  Проверка CRC 
expected_len = length(data_bits) + M;

received_data = received_after_sync(1:length(data_bits));
received_crc  = received_after_sync(length(data_bits)+1 : length(data_bits)+M);

calc_crc_rec = compute_crc(received_data, gen);
crc_ok = isequal(received_crc, calc_crc_rec);
if crc_ok
    fprintf('\nCRC OK - ошибок нет\n');
else
    fprintf('\nCRC error данные искажены\n');
end

data_only = received_data;
n_chars = floor(length(data_only)/8);
rec_text = '';
for k = 1:n_chars
    bits8 = data_only((k-1)*8+1 : k*8);
    val = 0;
    for b = 1:8
        val = val + bits8(b)*2^(8-b);
    end
    rec_text = [rec_text char(val)];
end

fprintf('\nПринятые данные: "%s"\n', rec_text);

%%  ASCII-декодирование
if crc_ok
    data_only = received_data;
    n_chars = floor(length(data_only)/8);
    rec_text = '';
    for k = 1:n_chars
        bits8 = data_only((k-1)*8+1 : k*8);
        val = 0;
        for b = 1:8
            val = val + bits8(b)*2^(8-b);
        end
        rec_text = [rec_text char(val)];
    end
    fprintf('\nВосстановленный текст: %s\n', rec_text);
else
    fprintf('\nТекст не восстановлен, ошибка CRC.\n');
end

%%  Спектры 
Nshort = max(1, floor(N/2));
Nmid = N;
Nlong = 2*N;

sig_short = repelem(tx_bits, Nshort);
sig_mid   = repelem(tx_bits, Nmid);
sig_long  = repelem(tx_bits, Nlong);

len_common = min([length(sig_short), length(sig_mid), length(sig_long)]);
sig_short = sig_short(1:len_common);
sig_mid   = sig_mid(1:len_common);
sig_long  = sig_long(1:len_common);

[f_s, S_s] = get_spectrum(sig_short, fs);
[f_m, S_m] = get_spectrum(sig_mid, fs);
[f_l, S_l] = get_spectrum(sig_long, fs);

figure;
plot(f_s, S_s); hold on;
plot(f_m, S_m);
plot(f_l, S_l);
title('Spectr: N/2 / N / N2');
xlabel('Hz'); ylabel('dB');
legend('N/2','N','N2');

fprintf('text: %s\n', user_fullname);
fprintf('L=%d, M=%d, G=%d\n', L, M, Glen);
fprintf('Смещение=%d, sigma=%.3f\n', offset_choice, sigma);
fprintf('Sync start=%d\n', sync_start);
fprintf('CRC OK=%d\n', crc_ok);

function crc = compute_crc(bits, gen)
    bs = bits(:)';
    k = length(gen)-1;
    dopzeros = [bs zeros(1,k)];
    gp = gen;
    n = length(dopzeros);
    i = 1;
    while i <= n - k
        if dopzeros(i) == 1
            dopzeros(i:i+length(gp)-1) = xor(dopzeros(i:i+length(gp)-1), gp);
        end
        i = i + 1;
    end
    crc = dopzeros(end-k+1:end);
end

function [f_axis, Sdb] = get_spectrum(sig, fs)
    nfft = 2^nextpow2(length(sig));
    S = fft(sig, nfft);
    Smag = abs(S(1:nfft/2));
    Sdb = 20*log10(Smag + eps);
    f_axis = (0:nfft/2-1)*(fs/nfft);
end

function gold = generate_gold(gen, G)
    
    L = length(gen)-1;           
    reg = ones(1,L);             
    gold = zeros(1,G);           
    
    for i = 1:G
        gold(i) = reg(end);      
        feedback = mod(sum(reg(gen(2:end)==1)),2); 
        reg = [feedback reg(1:end-1)];            
    end
end
