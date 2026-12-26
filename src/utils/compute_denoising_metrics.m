function [snrVal, mseVal, rmseVal, prdVal] = compute_denoising_metrics(originalSignal, denoisedSignal)
% COMPUTE_DENOISING_METRICS Compute quantitative wavelet denoising metrics.
%   [snrVal, mseVal, rmseVal, prdVal] = COMPUTE_DENOISING_METRICS(originalSignal, denoisedSignal)
%   evaluates signal quality preservation between the raw and denoised signals:
%     SNR  (dB) = 10 * log10( sum(x.^2) / sum((x - x_hat).^2) )
%     MSE       = mean((x - x_hat).^2)
%     RMSE      = sqrt(MSE)
%     PRD  (%)  = 100 * sqrt( sum((x - x_hat).^2) / sum(x.^2) )

    x = double(originalSignal(:));
    xHat = double(denoisedSignal(:));

    if numel(x) ~= numel(xHat)
        error('compute_denoising_metrics:LengthMismatch', ...
            'Original (%d) and denoised (%d) signals must have equal length.', ...
            numel(x), numel(xHat));
    end

    err = x - xHat;
    errEnergy = sum(err .^ 2);
    sigEnergy = sum(x .^ 2);

    mseVal = mean(err .^ 2);
    rmseVal = sqrt(mseVal);

    if errEnergy == 0
        snrVal = Inf;
    else
        snrVal = 10 * log10(sigEnergy / errEnergy);
    end

    if sigEnergy == 0
        prdVal = NaN;
    else
        prdVal = 100 * sqrt(errEnergy / sigEnergy);
    end
end
