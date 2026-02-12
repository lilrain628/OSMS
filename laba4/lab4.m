M = 5;
SEQ_LEN = 2^M - 1;
x = [0 1 0 1 0]; %10
y = [1 0 0 0 1]; %17
a = [0 1 0 1 1]; %11
b = [0 1 1 0 0]; %12
mseq_x = m_sequence(x);
mseq_y = m_sequence(y);
mseq_a = m_sequence(a);
mseq_b = m_sequence(b);

gold = gold_sequence(mseq_x, mseq_y);
gold_new = gold_sequence(mseq_a, mseq_b);

fprintf('Исходная последовательность Голда (%d бит):\n', SEQ_LEN);
fprintf('%d',gold);
fprintf('\n');
fprintf('Новая последовательность Голда (%d бит):\n', SEQ_LEN);
fprintf('%d',gold_new);
fprintf('\n');
autocorr = xcorr(gold*2-1, 'coeff');
lags = -SEQ_LEN+1:SEQ_LEN-1;

fprintf('\nАвтокорреляция:\n');
disp(table(lags', autocorr'));

cross_corr = xcorr(gold*2-1, gold_new*2-1, 'coeff'); 
fprintf('\nВзаимная корреляция:\n');
disp(table(lags', cross_corr'));

figure;
stem(lags, autocorr, 'filled');
grid on;
xlabel('Lag');
ylabel('Автокорреляция');
title('Автокорреляция послед. Голда');
function out = m_sequence(init)
    M = length(init);
    SEQ_LEN = 2^M - 1;
    reg = init;
    out = zeros(1, SEQ_LEN);
    for k = 1:SEQ_LEN
        out(k) = reg(5);                 
        feedback = xor(reg(3), reg(5));  
        reg(2:end) = reg(1:end-1);        
        reg(1) = feedback;
    end
end
function out = gold_sequence(a, b)
    out = xor(a, b);
end
