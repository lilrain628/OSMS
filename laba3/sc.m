
a = [0.3 0.2 -0.1 4.2 -2 1.5 0];
b = [0.3 4 -2.2 1.6 0.1 0.1 0.2];

N = length(a);
corr_znach = zeros(1, N);
for k = 0:N-1
    b_sdvig = circshift(b, k);   
    corr_znach(k+1) = sum(a.*b_sdvig);
    fprintf("%d\t%.3f\n", k, corr_znach(k+1));
end
lags = -6:6;
corr_minus = zeros(1, 13); 
for i = 1:6
    lag = -i;
    a_sdvig = circshift(a, i);
    corr_minus(i) = sum(a_sdvig .* b);
end
corr_minus(7) = sum(a .* b);
for i = 1:6
    if i <= N-1
        b_sdvig = circshift(b, i);
        corr_minus(7+i) = sum(a .* b_sdvig);
    else
        corr_minus(7+i) = 0;
    end
end

for i = 1:13
    fprintf("Сдвиг %d: %.3f\n", lags(i), corr_minus(i));
end

figure;
stem(lags, corr_minus, 'filled');
title('Взаимная корреляция');
xlabel('Сдвиг');
ylabel('Корреляция');
grid on;