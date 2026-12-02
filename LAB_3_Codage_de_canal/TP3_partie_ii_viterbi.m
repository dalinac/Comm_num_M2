% TP Codage de canal - Phase II (suite)
% Codes convolutifs et decodage de Viterbi
% (treillis et parametres repris du script partie_ii_2.m du prof)

clear all

messStr = 'MASTER UFR-ST UFC';
wCount = length(messStr);
msgBits = reshape((dec2bin(double(messStr), 8) - '0').', 1, 8*wCount);   % 136 bits

fs = 1e5;
Rb = 1e3;
gain = 1;
noiseLvl = 0.01;
BW = 2070;
nEssais = 500;

codes = [1 5 6];              % numeros des codes du prof (2 entrees, 3 sorties)

figure
hold on
for jt = codes
    if jt == 1                % code du schema de l'enonce
        consLength = [1 4];
        trellis = poly2trellis(consLength, [0 1 0; 1 0 16]);
    elseif jt == 5
        consLength = [3 4];
        trellis = poly2trellis(consLength, [7 6 3; 12 1 13]);
    elseif jt == 6
        consLength = [6 6];
        trellis = poly2trellis(consLength, [51 44 54; 22 43 35]);
    end
    K = max(consLength);
    tbRange = 1:floor(7.5*(K-1));

    VecCode = convenc(msgBits, trellis);          % 204 bits (rendement 2/3)
    WavCode = mywavegen(VecCode, 'unipolar_nrz', Rb, fs);
    index = (fs/Rb) * (1:length(VecCode));

    % une transmission decodee avec plusieurs profondeurs
    NoiWavCode = myCanal(WavCode, gain, noiseLvl, BW, fs);
    MaWavCode = myMatch('unipolar_nrz', NoiWavCode, Rb, fs);
    rVecCode = double(MaWavCode(index) > 0.5);
    fprintf('\ncode %d : %d etats, %d bits faux recus sur %d\n', jt, trellis.numStates, ...
            sum(rVecCode ~= VecCode), length(VecCode));
    for tb = [1 K-1 2*(K-1) max(tbRange)]
        decBits = vitdec(rVecCode, trellis, tb, 'trunc', 'hard');
        decStr = char(bin2dec(num2str(reshape(decBits, 8, wCount).'))).';
        fprintf('  tblen = %2d : %s   (%d bits faux)\n', tb, decStr, sum(decBits ~= msgBits));
    end

    % test en boucle : chaque signal recu est decode avec toutes les profondeurs
    nErr = zeros(1, length(tbRange));
    nBrut = 0;
    for e = 1:nEssais
        NoiWavCode = myCanal(WavCode, gain, noiseLvl, BW, fs);
        MaWavCode = myMatch('unipolar_nrz', NoiWavCode, Rb, fs);
        rVecCode = double(MaWavCode(index) > 0.5);
        nBrut = nBrut + sum(rVecCode ~= VecCode);
        for tb = tbRange
            decBits = vitdec(rVecCode, trellis, tb, 'trunc', 'hard');
            nErr(tb) = nErr(tb) + sum(decBits ~= msgBits);
        end
    end
    errM = 100 * nErr / (nEssais*length(msgBits));          % TEB en %
    fprintf('  TEB brut du canal : %.2f %%\n', 100*nBrut/(nEssais*length(VecCode)));
    fprintf('  TEB apres Viterbi (%%) : %s\n', sprintf('%.2f ', errM));

    plot(tbRange/(K-1), errM, '-*', 'DisplayName', ['code n° ', num2str(jt)]);
end
hold off
grid on
xlabel('profondeur de traceback / (K-1)')
ylabel('Err_{bit} (%)')
legend
title(sprintf('TEB moyen sur %d transmissions', nEssais))
saveas(gcf, 'fig_phase2_viterbi.png')
