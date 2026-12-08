clear; close all; clc;

%% Paramètres
N = 64;              % Nombre de récurrences
K = 100;             % Nombre de cases distance
seuil = 12;          % en dB
cd_cible = K/2;      % Case distance de la cible
fd_normalisee = 0.2; % fréquence Doppler

Puis_bruit_Q3 = 0;   % bruit pour la Q3 (sans contraste)
Puis_bruit_Q5 = 10;  % bruit pour la Q5 (avec contraste)

nrealisation = 100;
SNR_liste = -5:1:20;

% vecteurs pour stocker les résultats
Pd_Q3  = zeros(1, length(SNR_liste));
Pfa_Q3 = zeros(1, length(SNR_liste));
Pd_Q5  = zeros(1, length(SNR_liste));
Pfa_Q5 = zeros(1, length(SNR_liste));
Pd_10sc  = zeros(1, length(SNR_liste));   % NOUVEAU : bruit 10 dB SANS contraste
Pfa_10sc = zeros(1, length(SNR_liste));   % NOUVEAU

%% Boucle sur le SNR
for s = 1:length(SNR_liste)
    SNR = SNR_liste(s);

    nb_bonnes_Q3 = 0;    nb_mauvaises_Q3 = 0;
    nb_bonnes_Q5 = 0;    nb_mauvaises_Q5 = 0;
    nb_bonnes_10sc = 0;  nb_mauvaises_10sc = 0;   % NOUVEAU

    for r = 1:nrealisation

        % ----- Cas Q3 : bruit 0 dB, module carré + seuillage -----
        bruit = simulation_bruit(N, K, Puis_bruit_Q3);
        cible = simulation_cible(N, Puis_bruit_Q3, SNR, fd_normalisee);
        signal = bruit;
        signal(cd_cible, :) = signal(cd_cible, :) + cible;

        P = module_carre(signal);
        [cd_det, rec_det] = seuillage(P, seuil);

        nb_bonnes_Q3    = nb_bonnes_Q3    + sum(cd_det == cd_cible);
        nb_mauvaises_Q3 = nb_mauvaises_Q3 + sum(cd_det ~= cd_cible);

        % ----- Cas Q5 : bruit 10 dB -----
        bruit = simulation_bruit(N, K, Puis_bruit_Q5);
        cible = simulation_cible(N, Puis_bruit_Q5, SNR, fd_normalisee);
        signal = bruit;
        signal(cd_cible, :) = signal(cd_cible, :) + cible;

        P = module_carre(signal);

        % NOUVEAU : même signal, seuillage SANS contraste
        [cd_det_sc, rec_det_sc] = seuillage(P, seuil);
        nb_bonnes_10sc    = nb_bonnes_10sc    + sum(cd_det_sc == cd_cible);
        nb_mauvaises_10sc = nb_mauvaises_10sc + sum(cd_det_sc ~= cd_cible);

        % AVEC contraste (Q5)
        C = contraste(P, 8, 1);              % branches de 8, 1 case blanchie
        [cd_det, rec_det] = seuillage(C, seuil);

        nb_bonnes_Q5    = nb_bonnes_Q5    + sum(cd_det == cd_cible);
        nb_mauvaises_Q5 = nb_mauvaises_Q5 + sum(cd_det ~= cd_cible);
    end

    % probabilités pour ce SNR
    Pd_Q3(s)  = nb_bonnes_Q3 / (N * nrealisation);
    Pfa_Q3(s) = nb_mauvaises_Q3 / ((K-1) * N * nrealisation);
    Pd_Q5(s)  = nb_bonnes_Q5 / (N * nrealisation);
    Pfa_Q5(s) = nb_mauvaises_Q5 / ((K-1) * N * nrealisation);
    Pd_10sc(s)  = nb_bonnes_10sc / (N * nrealisation);                 % NOUVEAU
    Pfa_10sc(s) = nb_mauvaises_10sc / ((K-1) * N * nrealisation);      % NOUVEAU
end

%% Affichage des 2 courbes sur le même graphe
figure;
plot(SNR_liste, Pd_Q3, '-o'); hold on;
plot(SNR_liste, Pd_Q5, '-s');
plot([SNR_liste(1) SNR_liste(end)], [0.5 0.5], 'k--');   % repère Pd = 0.5
plot([SNR_liste(1) SNR_liste(end)], [0.9 0.9], 'k:');    % repère Pd = 0.9
grid on;
xlabel('SNR (dB)');
ylabel('Probabilité de bonnes détections');
title('Comparaison Q3 / Q5');
legend('Q3 : bruit 0 dB, sans contraste', ...
       'Q5 : bruit 10 dB, avec contraste', ...
       'Location', 'southeast');

%% SNR pour Pd = 0.5 et Pd = 0.9
SNR_05_Q3 = SNR_liste(find(Pd_Q3 >= 0.5, 1));
SNR_09_Q3 = SNR_liste(find(Pd_Q3 >= 0.9, 1));
SNR_05_Q5 = SNR_liste(find(Pd_Q5 >= 0.5, 1));
SNR_09_Q5 = SNR_liste(find(Pd_Q5 >= 0.9, 1));

disp('--- Q3 : sans contraste, bruit 0 dB ---')
disp(['Pd = 0.5 pour SNR = ' num2str(SNR_05_Q3) ' dB'])
disp(['Pd = 0.9 pour SNR = ' num2str(SNR_09_Q3) ' dB'])
disp(['Pfa moyenne = ' num2str(mean(Pfa_Q3))])

disp('--- Q5 : avec contraste, bruit 10 dB ---')
disp(['Pd = 0.5 pour SNR = ' num2str(SNR_05_Q5) ' dB'])
disp(['Pd = 0.9 pour SNR = ' num2str(SNR_09_Q5) ' dB'])
disp(['Pfa moyenne = ' num2str(mean(Pfa_Q5))])

%% (Pas demandé, pour visualiser) Probabilité de bonne décision
% Pbd = moyenne entre :
%   - Pd       : la cible est vue quand elle est là
%   - 1 - Pfa  : rien n'est détecté là où il n'y a que du bruit
% Pbd = 1   -> algo parfait
% Pbd = 0.5 -> pas mieux que le hasard
Pbd_sans = (Pd_10sc + (1 - Pfa_10sc)) / 2;   % bruit 10 dB, sans contraste
Pbd_avec = (Pd_Q5   + (1 - Pfa_Q5))   / 2;   % bruit 10 dB, avec contraste
Pbd_Q3   = (Pd_Q3   + (1 - Pfa_Q3))   / 2;   % bruit 0 dB, sans contraste (référence)

figure;
plot(SNR_liste, Pbd_sans, '-o'); hold on;
plot(SNR_liste, Pbd_avec, '-s');
% (facultatif) courbe de référence Q3 : décommenter pour l'afficher
% plot(SNR_liste, Pbd_Q3, '-^');
grid on;
xlabel('SNR (dB)');
ylabel('Probabilité de bonne décision');
title('Bonne décision globale : sans / avec contraste (bruit 10 dB)');
legend('Sans contraste', 'Avec contraste', 'Location', 'southeast');
% si tu décommentes la courbe Q3, ajoute 'Q3 (bruit 0 dB)' dans la legend

disp('--- Bruit 10 dB : comparaison des fausses alarmes ---')
disp(['Pfa moyenne sans contraste : ' num2str(mean(Pfa_10sc))])
disp(['Pfa moyenne avec contraste : ' num2str(mean(Pfa_Q5))])

%% (Facultatif) Fausses alarmes seules, en échelle log
% figure;
% semilogy(SNR_liste, Pfa_10sc, '-o'); hold on;
% semilogy(SNR_liste, Pfa_Q5, '-s');
% grid on;
% xlabel('SNR (dB)'); ylabel('Pfa (échelle log)');
% title('Probabilité de fausse alarme : sans / avec contraste');
% legend('Sans contraste', 'Avec contraste');
% % attention : les points où Pfa = 0 ne s'affichent pas en échelle log