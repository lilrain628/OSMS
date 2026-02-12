close all; clear; clc;

user_fullname = input('Введите имя и фамилию латиницей: ', 's');
N = input('Введите число отсчётов на бит N (например, 10): ');
fs = 1000; fprintf('fs = %d Гц\n', fs);

M = 7;  
gen = [1 1 0 1 1 1 1 0];

gold_str = '1101110101000010010110011111000';
gold_bits = arrayfun(@(c) str2double(c), gold_str);
%m_gold = 5;

%rng('shuffle'); 
%gold_bits = generate_gold(m_gold);

Glen = length(gold_bits);

offset_choice = input('Введите смещение вставки  0 - 2N(L+M+G)): ');
sigma = input('Введите σ шума (например, 0.1-0.5): ');

% ASCII кодирование 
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

%CRC
crc_bits = compute_crc(data_bits, gen);
fprintf('\nCRC = '); disp(crc_bits);

data_with_crc = [data_bits crc_bits];

%Добавление Gold
tx_bits = [gold_bits data_with_crc];
total_bits_len = length(tx_bits);

figure; stem(tx_bits,'filled'); title('Код Голда+данные+CRC');

%Формирование отсчётов 
samples_per_symbol = N;
sig_samples = repelem(tx_bits, samples_per_symbol);

figure; plot(sig_samples(1:200),'LineWidth',1.2); title('Tx временные отсчеты');

%нулевой массив длиной 2хNx(L+M+G)
Signal_len = 2 * samples_per_symbol * total_bits_len;
Signal = zeros(1, Signal_len);

max_offset = Signal_len - length(sig_samples);
offset_choice = max(0, min(offset_choice, max_offset));

Signal(offset_choice+1 : offset_choice+length(sig_samples)) = sig_samples;

figure; plot(Signal(1:500),'LineWidth',1.2); title('Signal с задержкой',offset_choice);

%Добавление шума
noise = sigma .* randn(1, Signal_len);
rx_signal = Signal + noise;

figure; plot(rx_signal(1:500),'LineWidth',1.2); title('Rx noisy signal');

% Корреляция 
gold_upsampled = repelem(gold_bits, samples_per_symbol);
[corr_result, lags] = xcorr(rx_signal, gold_upsampled);
[~, peak_idx] = max(corr_result);
peak_lag = lags(peak_idx);

sync_start = peak_lag + 1;
sync_end   = sync_start + length(gold_upsampled) - 1;

fprintf('\nSync start = %d\n', sync_start);
figure;
plot(lags, corr_result, 'LineWidth', 1.2);
hold on;
plot(peak_lag, corr_result(peak_idx), 'ro', 'MarkerSize', 10, 'LineWidth', 2);
xlabel('Лаг');
ylabel('Амплитуда корреляции');
title('xcorr с Gold кодом');
legend('xcorr', 'Пик');
grid on;

% Обрезка после синхронизации
aligned_signal = rx_signal(sync_start:end);
needed_samples = samples_per_symbol * total_bits_len;
aligned_signal = aligned_signal(1:needed_samples);

%Демодуляция 
num_symbols_est = floor(length(aligned_signal)/samples_per_symbol);
received_bits = zeros(1, num_symbols_est);
P = 0.5;
for i = 1:num_symbols_est
    segment = aligned_signal((i-1)*samples_per_symbol + 1 : i*samples_per_symbol);
    received_bits(i) = mean(segment) >= P;
end

figure; stem(received_bits,'filled'); title('Received bits');

%Удаление Gold
received_after_sync = received_bits(Glen+1:end);

%Проверка CRC 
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

%ASCII декодирование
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
 
% Nshort = max(1, floor(N/2));
% Nmid = N;
% Nlong = 2*N;
% 
% sig_short = repelem(tx_bits, Nshort);
% sig_mid   = repelem(tx_bits, Nmid);
% sig_long  = repelem(tx_bits, Nlong);
% 
% len_common = min([length(sig_short), length(sig_mid), length(sig_long)]);
% sig_short = sig_short(1:len_common);
% sig_mid   = sig_mid(1:len_common);
% sig_long  = sig_long(1:len_common);
% 
% [f_s, S_s] = get_spectrum(sig_short, fs);
% [f_m, S_m] = get_spectrum(sig_mid, fs);
% [f_l, S_l] = get_spectrum(sig_long, fs);
% 
% figure;
% plot(f_s, S_s); hold on;
% plot(f_m, S_m);
% plot(f_l, S_l);
% title('Spectr: N/2 / N / N2');
% xlabel('Hz'); ylabel('dB');
% legend('N/2','N','N2');

fprintf('text: %s\n', user_fullname);
fprintf('L=%d, M=%d, G=%d\n', L, M, Glen);
fprintf('Смещение=%d, sigma=%.3f\n', offset_choice, sigma);
fprintf('Sync start=%d\n', sync_start);
fprintf('CRC OK=%d\n', crc_ok);

user_fullname_stat = 'Test User';
offset_choice_stat = 100;

N_values = 2:150;
sigma_values_1 = [0.2, 0.4, 0.6, 0.8, 1.0, 1.8];
num_trials = 100;
prob_success_N = zeros(length(sigma_values_1), length(N_values));

for s_idx = 1:length(sigma_values_1)
    for n_idx = 1:length(N_values)
        success_count = 0;
        for trial = 1:num_trials
            [crc_ok_result, ~] = run_experiment(user_fullname_stat, N_values(n_idx), sigma_values_1(s_idx), offset_choice_stat);
            if crc_ok_result
                success_count = success_count + 1;
            end
        end
        prob_success_N(s_idx, n_idx) = success_count / num_trials;
    end
end

figure;
hold on;
for s_idx = 1:length(sigma_values_1)
    plot(N_values, prob_success_N(s_idx, :), 'LineWidth', 1.5, 'DisplayName', sprintf('σ=%.1f', sigma_values_1(s_idx)));
end
xlabel('N');
ylabel('Вероятность декодирования');
legend;
grid on;

sigma_values_2 = 0:0.1:4;
N_values_2 = [10, 50, 100, 200];
num_trials_2 = 50;
max_corr_peaks = zeros(length(N_values_2), length(sigma_values_2));
prob_success_sigma = zeros(length(N_values_2), length(sigma_values_2));

for n_idx = 1:length(N_values_2)
    for s_idx = 1:length(sigma_values_2)
        corr_peaks_trial = [];
        success_count = 0;
        for trial = 1:num_trials_2
            [crc_ok_result, max_corr] = run_experiment(user_fullname_stat, N_values_2(n_idx), sigma_values_2(s_idx), offset_choice_stat);
            corr_peaks_trial = [corr_peaks_trial, max_corr];
            if crc_ok_result
                success_count = success_count + 1;
            end
        end
        max_corr_peaks(n_idx, s_idx) = mean(corr_peaks_trial);
        prob_success_sigma(n_idx, s_idx) = success_count / num_trials_2;
    end
end

max_corr_peaks_norm = zeros(size(max_corr_peaks));
for n_idx = 1:length(N_values_2)
    max_at_zero = max_corr_peaks(n_idx, 1);
    if max_at_zero > 0
        max_corr_peaks_norm(n_idx, :) = max_corr_peaks(n_idx, :) / max_at_zero;
    else
        max_corr_peaks_norm(n_idx, :) = zeros(size(max_corr_peaks(n_idx, :)));
    end
end

colors = [0 0.4470 0.7410; 0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250; 0.4940 0.1840 0.5560];
line_styles_left = {'-', '-', '-', '-'};
line_styles_right = {'--', '--', '--', '--'};
line_widths = [2.5, 2, 1.5, 1];

figure;
yyaxis left;
hold on;
for n_idx = 1:length(N_values_2)
    plot(sigma_values_2, max_corr_peaks_norm(n_idx, :), 'LineWidth', line_widths(n_idx), ...
         'Color', colors(n_idx,:), 'LineStyle', line_styles_left{n_idx}, ...
         'DisplayName', sprintf('N=%d (пик)', N_values_2(n_idx)));
end
ylabel('максимум пик корреляции');
ylim([0 1]);
xlabel('σ');
grid on;

yyaxis right;
for n_idx = 1:length(N_values_2)
    plot(sigma_values_2, prob_success_sigma(n_idx, :), 'LineWidth', line_widths(n_idx), ...
         'Color', colors(n_idx,:), 'LineStyle', line_styles_right{n_idx}, ...
         'DisplayName', sprintf('N=%d (вероятность)', N_values_2(n_idx)));
end
ylabel('Вероятность декодирования');
ylim([0 1]);
legend('Location', 'best');
grid on;

function [crc_ok, max_corr_peak] = run_experiment(user_fullname, N, sigma, offset_choice)
    fs = 1000;
    M = 7;  
    gen = [1 1 0 1 1 1 1 0];
    gold_str = '1101110101000010010110011111000';
    gold_bits = arrayfun(@(c) str2double(c), gold_str);
    Glen = length(gold_bits);
    
    name_chars = uint8(user_fullname);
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
    
    crc_bits = compute_crc(data_bits, gen);
    data_with_crc = [data_bits crc_bits];
    tx_bits = [gold_bits data_with_crc];
    total_bits_len = length(tx_bits);
    
    samples_per_symbol = N;
    sig_samples = repelem(tx_bits, samples_per_symbol);
    Signal_len = 2 * samples_per_symbol * total_bits_len;
    Signal = zeros(1, Signal_len);
    max_offset = Signal_len - length(sig_samples);
    offset_choice = max(0, min(offset_choice, max_offset));
    Signal(offset_choice+1 : offset_choice+length(sig_samples)) = sig_samples;
    
    noise = sigma .* randn(1, Signal_len);
    rx_signal = Signal + noise;
    
    gold_upsampled = repelem(gold_bits, samples_per_symbol);
    [corr_result, lags] = xcorr(rx_signal, gold_upsampled);
    [max_corr_peak, peak_idx] = max(corr_result);
    mean_corr = mean(abs(corr_result));
    if mean_corr > 0
        max_corr_peak = max_corr_peak / mean_corr;
    end
    peak_lag = lags(peak_idx);
    sync_start = peak_lag + 1;
    
    if sync_start < 1 || sync_start > length(rx_signal)
        crc_ok = false;
        return;
    end
    
    aligned_signal = rx_signal(sync_start:end);
    needed_samples = samples_per_symbol * total_bits_len;
    if length(aligned_signal) < needed_samples
        crc_ok = false;
        return;
    end
    aligned_signal = aligned_signal(1:needed_samples);
    
    num_symbols_est = floor(length(aligned_signal)/samples_per_symbol);
    received_bits = zeros(1, num_symbols_est);
    P = 0.5;
    for i = 1:num_symbols_est
        segment = aligned_signal((i-1)*samples_per_symbol + 1 : i*samples_per_symbol);
        received_bits(i) = mean(segment) >= P;
    end
    
    if length(received_bits) < Glen
        crc_ok = false;
        return;
    end
    received_after_sync = received_bits(Glen+1:end);
    
    if length(received_after_sync) < length(data_bits) + M
        crc_ok = false;
        return;
    end
    
    received_data = received_after_sync(1:length(data_bits));
    received_crc  = received_after_sync(length(data_bits)+1 : length(data_bits)+M);
    calc_crc_rec = compute_crc(received_data, gen);
    crc_ok = isequal(received_crc, calc_crc_rec);
end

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
