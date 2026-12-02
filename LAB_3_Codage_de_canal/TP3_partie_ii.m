% TP Codage de canal - Phase II
% Correction d'erreur par code de Hamming (7,4)
% (squelette TP2_partie-ii.m du prof complete)

clear all

messStr = 'MASTER UFR-ST UFC';
wCount = length(messStr);
mm = 3;
nn = 2^mm-1;                  % 7
kk = nn-mm;                   % 4
mess = dec2bin(double(messStr), 8) - '0';       % 17x8, un caractere par ligne
mess = reshape(mess.', kk, 2*wCount).';          % 34x4, deux blocs de 4 bits par caractere

[H,G] = hammgen(mm);          % H : 3x7, G : 4x7 (bits de message en colonnes 4 a 7)

fs = 1e5;
Rb = 1e3;
gain = 1;
noiseLvl = 0.01;
BW = 2100;

gfCode = gf(mess,1) * gf(G,1);                   % 34x7
gfVecCode = reshape(gfCode.', 1, 2*wCount*nn);   % 238 bits a la suite
VecCode = gfVecCode.x;
WavCode = mywavegen(double(VecCode), 'unipolar_nrz', Rb, fs);
NoiWavCode = myCanal(WavCode, gain, noiseLvl, BW, fs);
MaWavCode = myMatch('unipolar_nrz', NoiWavCode, Rb, fs);
index = (fs/Rb) * (1:2*wCount*nn);               % fin de chaque bit
rVecCode = double(MaWavCode(index) > 0.5);       % decision a seuil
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
title('Hamming (7,4) : signaux sur toute la trame')
subplot(2,1,2)
hold off
mywaveplot(WavCode, Rb, fs, 'b');
hold on
mywaveplot(NoiWavCode, Rb, fs, 'r');
mywaveplot(MaWavCode, Rb, fs, 'g');
hold off
xlim([0 14/Rb])                                   % zoom sur le premier caractere
title('Zoom sur les 14 premiers bits')
legend('emis', 'apres canal', 'filtre adapte')
saveas(gcf, 'fig_phase2_hamming.png')

reshCode7 = reshape(rVecCode, nn, 2*wCount).';   % 34x7
Rmess = reshCode7(:, mm+1:nn);                    % partie message : colonnes 4 a 7
Rmess = reshape(Rmess.', 8, wCount).';            % 17x8
RmessStr = reshape([char(bin2dec(num2str(Rmess))).' ; blanks(wCount)], 1, 2*wCount);

gfErr = gf(reshCode7,1) * gf(H,1).';              % syndrome 34x3
binErr = double(gfErr.x);
ErrStr = char(binErr.' + '0');                    % 3 lignes de 34

[RmessStr ; ErrStr]

% correction : le syndrome est egal a la colonne de H a la position de l'erreur
corrCode7 = reshCode7;
for jj = 1:length(binErr)
    for ii = 1:nn
        if isequal(binErr(jj,:), H(:,ii).')
            corrCode7(jj,ii) = 1 - corrCode7(jj,ii);
        end
    end
end

Cmess = corrCode7(:, mm+1:nn);
Cmess = reshape(Cmess.', 8, wCount).';
CmessStr = reshape([char(bin2dec(num2str(Cmess))).' ; blanks(wCount)], 1, 2*wCount);

CmessStr

fprintf('bits faux en reception : %d / %d\n', sum(rVecCode ~= double(VecCode)), 2*wCount*nn);
fprintf('caracteres faux avant correction : %d\n', sum(RmessStr(1:2:end) ~= messStr));
fprintf('caracteres faux apres correction : %d\n', sum(CmessStr(1:2:end) ~= messStr));
