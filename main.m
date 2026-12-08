clear; close all; clc;
%% Paramètres
N = 64;              
K = 100;            
seuil = 12;          % dB
Puis_bruit = 10;      % dB
SNR = 30;            % db
cd_cible = K/2;      % 
fd_normalisee = 0.2; 

%% Question 1
%bruit
bruit = simulation_bruit(N, K, Puis_bruit);
P_bruit_mes = 10*log10(mean(abs(bruit(:)).^2));
disp(['Puissance du bruit : ' num2str(P_bruit_mes) ' dB'])

%Cible 
cible = simulation_cible(N, Puis_bruit, SNR, fd_normalisee);
P_cible_mes = 10*log10(mean(abs(cible).^2));
disp(['Puissance de la cible : ' num2str(P_cible_mes) ' dB'])

%Signal reçu 
signal = bruit;
signal(cd_cible, :) = signal(cd_cible, :) + cible;

% --- Affichage en dB ---
figure;
imagesc(10*log10(abs(signal).^2));
colorbar;
xlabel('Récurrences');
ylabel('Cases distance');
title('Signal reçu (cible + bruit) en dB');

%% Question 2 : module au carré + seuillage
P = module_carre(signal);                  % puissance de chaque case (K x N)
[cd_det, rec_det] = seuillage(P, seuil);   % coordonnées des détections

figure;
imagesc(10*log10(P)); colorbar; hold on;
plot(rec_det, cd_det, 'r.', 'MarkerSize', 12);   % détections en rouge
xlabel('Récurrences'); ylabel('Cases distance');
title('Puissance du signal (dB) + détections');


%% Q3
%% Q3
nb_bonnes = sum(cd_det == cd_cible);
P_bonnes = nb_bonnes / N;

% mauvaises détections = détections sur toutes les autres lignes
nb_mauvaises = sum(cd_det ~= cd_cible);
P_mauvaises = nb_mauvaises / ((K-1)*N);

disp(['Probabilité de bonnes détections : ' num2str(P_bonnes)])
disp(['Probabilité de mauvaises détections : ' num2str(P_mauvaises)])


%% Question 4 : bruit fort -> contraste (TFAC)
SNR_Q4 = 30;                 % SNR demandé
Puis_bruit_Q4 = [0 10];      % 2 puissances de bruit à comparer

figure;
for i = 1:length(Puis_bruit_Q4)
    Pb = Puis_bruit_Q4(i);

    % Nouveau signal avec ce niveau de bruit
    bruit_Q4 = simulation_bruit(N, K, Pb);
    cible_Q4 = simulation_cible(N, Pb, SNR_Q4, fd_normalisee);
    signal_Q4 = bruit_Q4;
    signal_Q4(cd_cible, :) = signal_Q4(cd_cible, :) + cible_Q4;

    % Chaîne de traitement : module au carré + contraste + seuillage
    P_Q4 = module_carre(signal_Q4);
    C_Q4 = contraste(P_Q4, 8, 1);
    [cd_det_Q4, rec_det_Q4] = seuillage(C_Q4, seuil);

    % Affichage
    subplot(1, 2, i);
    imagesc(10*log10(C_Q4)); colorbar; hold on;
    plot(rec_det_Q4, cd_det_Q4, 'r.', 'MarkerSize', 12);
    xlabel('Récurrences'); ylabel('Cases distance');
    title(['Contraste (dB), Puis\_bruit = ' num2str(Pb) ' dB']);

    % Bilan dans la console
    fprintf('Puis_bruit = %d dB : %d bonnes, %d fausses alarmes\n', ...
        Pb, sum(cd_det_Q4 == cd_cible), sum(cd_det_Q4 ~= cd_cible));
end