function C = contraste(P, L, garde)
% P     : tableau K x N des modules au carré
% L     : longueur de chaque branche (8)
% garde : cases blanchies autour de la case sous test (1)

[K, N] = size(P);
C = zeros(K, N);

for k = 1:K
    haut = k-garde-L : k-garde-1;      % branche au-dessus
    bas  = k+garde+1 : k+garde+L;      % branche en dessous
    voisins = [haut bas];
    voisins = voisins(voisins >= 1 & voisins <= K);   % on reste dans le tableau

    moy = mean(P(voisins, :), 1);      % moyenne des voisins, pour chaque récurrence
    C(k, :) = P(k, :) ./ moy;          % case sous test / moyenne
end
end