function bruit = simulation_bruit(N, K, Puis_bruit)

P = 10^(Puis_bruit/10);   % dB => linéaire
bruit = sqrt(P/2) * (randn(K, N) + 1i*randn(K, N));


end