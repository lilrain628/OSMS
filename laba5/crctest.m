G_list = {
    [1 0 1], %2бита
    [1 1 0 1],%3бита
    [1 0 0 1 1],%4бита
    [1 1 0 1 1 1 1 0] %7бит
};
crc_len = cellfun(@(g) length(g) - 1, G_list);
data_len = [250, 1024];
num_data = length(data_len);
num = 100;
avg_time = zeros(length(G_list), num_data);
for data_idx = 1:num_data
    N = data_len(data_idx);
    data = randi([0 1], 1, N);
    for crc_idx = 1:length(G_list)
        G = G_list{crc_idx};
        times = zeros(1, num);
        
        for exp = 1:num
            tic;
            crc = calc_crc(data, G); 
            times(exp) = toc;
        end
        
        avg_time(crc_idx, data_idx) = mean(times);
    end
end

figure;
plot(crc_len, avg_time(:, 1), '-o', 'LineWidth', 1.5, 'MarkerSize', 8);
hold on;
plot(crc_len, avg_time(:, 2), '-s', 'LineWidth', 1.5, 'MarkerSize', 8);
xlabel('длина CRC');
ylabel('среднее время, с');
legend('250бит', '1024бит', 'Location', 'northwest');
grid on;

for crc_idx = 1:length(G_list)
    fprintf('длина CRC = %d бит: N = 250  avg_t=%.3e с,   N = 1024  avg_t=%.3e с\n', ...
        crc_len(crc_idx), avg_time(crc_idx, 1), avg_time(crc_idx, 2));
end

function crc = calc_crc(data, G)
    N = length(data);
    LEN = length(G) - 1;
    temp = [data, zeros(1, LEN)];
    for i = 1:N
        if temp(i) == 1
            for j = 1:length(G)
                if i+j-1 <= length(temp)
                    temp(i+j-1) = xor(temp(i+j-1), G(j));
                end
            end
        end
    end
    crc = temp(N+1:end);
end