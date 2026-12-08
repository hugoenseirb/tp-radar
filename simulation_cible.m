function cible = simulation_cible(N, Puis_bruit, SNR, fd_normalisee)
P_cible_dB = Puis_bruit + SNR;     
P_cible = 10^(P_cible_dB/10);      % linéaire
A = sqrt(P_cible);                 % amplitude

n = 0:N-1;                         
cible = A * exp(1i*2*pi*fd_normalisee*n);

end