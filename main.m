clear; close all; clc;
%% Paramètres
N = 64;              
K = 100;            
seuil = 12;          % dB
Puis_bruit = 0;      % dB
SNR = 20;            % db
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