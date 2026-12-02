% TP Codage de canal - Phase I
% Detection d'erreur par bit de parite, code C(8,7)

clear all

messStr = 'MASTER UFR-ST UFC';
wCount = length(messStr);
nn = 8;                       % longueur du mot de code
kk = 7;                       % longueur du mot de donnee (ASCII 7 bits)

% chaine -> matrice binaire 17x7
mess = dec2bin(double(messStr), kk) - '0';

% matrice generatrice et matrice de controle
G = [eye(kk), ones(kk,1)];
H = ones(1,nn);

% parametres de la transmission
fs = 1e5;
Rb = 1e3;
gain = 1;
noiseLvl = 0.01;
BW = 2100;

% codage dans le corps de Galois
gfCode = gf(mess,1) * gf(G,1);
gfVecCode = reshape(gfCode.', 1, wCount*nn);
VecCode = gfVecCode.x;

% emission
WavCode = mywavegen(double(VecCode), 'unipolar_nrz', Rb, fs);
NoiWavCode = myCanal(WavCode, gain, noiseLvl, BW, fs);
MaWavCode = myMatch('unipolar_nrz', NoiWavCode, Rb, fs);

% decision : on echantillonne en fin de chaque bit
index = (fs/Rb) * (1:wCount*nn);
rVecCode = double(MaWavCode(index) > 0.5);    % decision a seuil
rWavCode = mywavegen(rVecCode, 'unipolar_nrz', Rb, fs);

figure
subplot(2,1,1)
hold off
mywaveplot(WavCode, Rb, fs, 'b');
hold on
mywaveplot(NoiWavCode, Rb, fs, 'r');
mywaveplot(MaWavCode, Rb, fs, 'g');
mywaveplot(rWavCode-WavCode-1.5, Rb, fs, 'k');
hold off
title('Bit de parite : signaux sur toute la trame')
subplot(2,1,2)
hold off
mywaveplot(WavCode, Rb, fs, 'b');
hold on
mywaveplot(NoiWavCode, Rb, fs, 'r');
mywaveplot(MaWavCode, Rb, fs, 'g');
hold off
xlim([0 16/Rb])                                   % zoom sur les deux premiers caracteres
title('Zoom sur les 16 premiers bits')
legend('emis', 'apres canal', 'filtre adapte')
saveas(gcf, 'fig_phase1_parite.png')

% reconstruction du message
reshCode8 = reshape(rVecCode, nn, wCount).';
Rmess = reshCode8(:, 1:kk);
RmessStr = char(bin2dec(num2str(Rmess))).';

% syndrome : detecte les caracteres errones sans les corriger
gfErr = gf(reshCode8,1) * gf(H.',1);
binErr = gfErr.x;
ErrStr = char(double(binErr).' + '0');

[RmessStr ; ErrStr]

fprintf('bits faux en reception : %d / %d\n', sum(rVecCode ~= double(VecCode)), wCount*nn);
fprintf('caracteres faux : %d, signales par le syndrome : %d\n', sum(RmessStr ~= messStr), sum(binErr ~= 0));
