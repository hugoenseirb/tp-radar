clear; close all; clc;

%% Paramètres
N = 64;              % à changer pour la fin de la Q7 (16, 32, 64, 128)
K = 20;              % réduit pour aller plus vite
seuil = 12;
cd_cible = K/2;
fd_normalisee = 0.25;  % tombe pile sur une case FFT
Puis_bruit = 10;

nrealisation = 500;
SNR_liste = -15:1:5;

case_fd = round(fd_normalisee*N) + N/2 + 1;   % colonne de la cible après fftshift
Pd = zeros(1, length(SNR_liste));

%% Boucle sur le SNR
for s = 1:length(SNR_liste)
    SNR = SNR_liste(s);
    nb_bonnes = 0;

    for r = 1:nrealisation
        bruit = simulation_bruit(N, K, Puis_bruit);
        cible = simulation_cible(N, Puis_bruit, SNR, fd_normalisee);
        signal = bruit;
        signal(cd_cible, :) = signal(cd_cible, :) + cible;

        S = fft_radar(signal);            % FFT
        P = module_carre(S);              % module au carré
        C = contraste(P, 8, 1);           % contraste
        [cd_det, f_det] = seuillage(C, seuil);   % seuillage

        % bonne détection = bonne case distance ET bonne case fréquence
        if any(cd_det == cd_cible & f_det == case_fd)
            nb_bonnes = nb_bonnes + 1;
        end
    end

    Pd(s) = nb_bonnes / nrealisation;
end

%% Affichage
figure;
plot(SNR_liste, Pd, '-o'); grid on;
xlabel('SNR (dB)'); ylabel('Probabilité de bonne détection');
title(['Q7 : avec FFT, N = ' num2str(N)]);

SNR_05 = SNR_liste(find(Pd >= 0.5, 1));
SNR_09 = SNR_liste(find(Pd >= 0.9, 1));
disp(['N = ' num2str(N) ' : Pd = 0.5 pour SNR = ' num2str(SNR_05) ' dB'])
disp(['N = ' num2str(N) ' : Pd = 0.9 pour SNR = ' num2str(SNR_09) ' dB'])