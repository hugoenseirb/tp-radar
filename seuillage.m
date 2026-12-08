function [cd_det, rec_det] = seuillage(P, seuil)
% P     : tableau K x N des modules au carré (linéaire)
% seuil : seuil de détection en dB
% cd_det  : cases distance des détections
% rec_det : récurrences des détections
P_dB = 10*log10(P); % passage en dB
[cd_det, rec_det] = find(P_dB > seuil); %ligne = case distance, col = récurrence
end