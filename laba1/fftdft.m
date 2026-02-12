function compare_fft_dft()
    sizes = [128, 256,512, 1024,2048,4096];
    num_trials = 100;
    
    results = zeros(length(sizes), 3);
    
    for i = 1:length(sizes)
        N = sizes(i);
        x = randn(1, N);
        
        t_fft = 0;
        for trial = 1:num_trials
            tic;
            X_fft = fft(x);
            t_fft = t_fft + toc;
        end
        t_fft_avg = t_fft / num_trials;
        
        t_dft = 0;
        for trial = 1:num_trials
            tic;
            X_dft = direct_dft(x);
            t_dft = t_dft + toc;
        end
        t_dft_avg = t_dft / num_trials;
        
        results(i, :) = [N, t_fft_avg, t_dft_avg];
        fprintf('N=%d: БПФ=%.6fс, ДПФ=%.6fс\n', N, t_fft_avg, t_dft_avg);
    end
    
    figure;
    semilogy(results(:,1), results(:,2), 'b-o', 'LineWidth', 2, 'DisplayName', 'БПФ');
    hold on;
    semilogy(results(:,1), results(:,3), 'r-s', 'LineWidth', 2, 'DisplayName', 'ДПФ');
    xlabel('N');
    ylabel('t, c');
    title('БПФ и ДПФ');
    legend;
    grid on;
end

function X = direct_dft(x)
    N = length(x);
    X = zeros(1, N);
    for k = 0:N-1
        for n = 0:N-1
            X(k+1) = X(k+1) + x(n+1) * exp(-1j*2*pi*k*n/N);
        end
    end
end