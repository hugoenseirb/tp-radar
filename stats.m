clear; close all; clc;

%% Paramètres 
N = 64;
K = 100;
seuil = 12;        
Puis_bruit = 0;      
cd_cible = K/2;
fd_normalisee = 0.2;

nrealisation = 100;
SNR_liste = -5:1:20;           % SNR de -5 à 20 dB par pas de 1

Proba_det  = zeros(1, length(SNR_liste));   % proba bonnes détections
Proba_false = zeros(1, length(SNR_liste));   % proba mauvaises détections

%% Boucle sur le SNR
for s = 1:length(SNR_liste)
    SNR = SNR_liste(s);
    nb_bonnes = 0;
    nb_mauvaises = 0;

    
    for r = 1:nrealisation
        bruit = simulation_bruit(N, K, Puis_bruit);
        cible = simulation_cible(N, Puis_bruit, SNR, fd_normalisee);
        signal = bruit;
        signal(cd_cible, :) = signal(cd_cible, :) + cible;

        P = module_carre(signal);
        [cd_det, rec_det] = seuillage(P, seuil);

        nb_bonnes    = nb_bonnes    + sum(cd_det == cd_cible);
        nb_mauvaises = nb_mauvaises + sum(cd_det ~= cd_cible);
    end

    Proba_det(s)  = nb_bonnes / (N * nrealisation);
    P_false(s) = nb_mauvaises / ((K-1) * N * nrealisation);
end

%% Affichage
figure;
plot(SNR_liste, Proba_det, '-o');
grid on;
xlabel('SNR (dB)');
ylabel('Probabilité de bonnes détections');
title('Proba_Det en fonction du SNR (module carré + seuillage)');


SNR_05 = SNR_liste(find(Proba_det >= 0.5, 1));
SNR_09 = SNR_liste(find(Proba_det>=0.9,1)); 

disp(['Proba_det = 0.5 atteint pour SNR = ' num2str(SNR_05) ' dB'])
disp(['Proba_det = 0.9 atteint pour SNR = ' num2str(SNR_09) ' dB'])

