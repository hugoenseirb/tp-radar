function S = fft_radar(signal)
S = fft(signal, [], 2);    
S = fftshift(S, 2);        

end
