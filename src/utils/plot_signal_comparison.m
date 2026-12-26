function plot_signal_comparison(t, originalSegment, denoisedSegment, figTitle, origTitle, denoisedTitle)
% PLOT_SIGNAL_COMPARISON Plot raw vs. wavelet-denoised signal waveforms.
%   PLOT_SIGNAL_COMPARISON(t, originalSegment, denoisedSegment, figTitle, origTitle, denoisedTitle)
%   creates a two-panel figure comparing the original and denoised segments.

    figure('Name', figTitle, 'NumberTitle', 'off');

    subplot(2, 1, 1);
    plot(t, originalSegment);
    title(origTitle, 'Interpreter', 'none');
    xlabel('Time (s)');
    ylabel('Amplitude');
    grid on;

    subplot(2, 1, 2);
    plot(t, denoisedSegment);
    title(denoisedTitle, 'Interpreter', 'none');
    xlabel('Time (s)');
    ylabel('Amplitude');
    grid on;
end
