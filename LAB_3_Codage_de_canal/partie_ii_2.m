clear all

messStr='l''université Marie et Louis Pasteur investit à nouveau le mythique festival des Eurockéennes de Belfort.';
messStr='MASTER UFR-ST UFC';
wCount=length(messStr);

k = 2;
n = 3;
tmess=dec2bin(messStr+0,8)-'0';
mess=reshape(tmess',1,wCount*8)';
figure(555);clf;hold on;
for jt=[1,5,6]
    if jt==1
        consLength = [1,4];
        trellis = poly2trellis(consLength,[0 1 0; 1 0 16]);
    elseif jt==2
        consLength = [3,3];
        trellis = poly2trellis(consLength,[2 5 7; 7 1 4]);
    elseif jt==3
        consLength = [2,3];
        trellis = poly2trellis(consLength,[2 3 3; 7 1 6]);
    elseif jt==4
        consLength = [6,6];
        trellis = poly2trellis(consLength,[63 51 34; 52 37 55]);
    elseif jt==5
        consLength = [3,4];
        trellis = poly2trellis(consLength,[7 6 3; 12 1 13]);
    elseif jt==6
        consLength = [6,6];
        trellis = poly2trellis(consLength,[51 44 54; 22 43 35]);
    end
    tbRange = 1:7.5*(max(consLength)-1);
    VecCode = convenc(mess,trellis);
    %%
    fs=1e5;
    Rb=1e3;
    gain=1;
    noiseLvl=0.01;
    BW=2070;
    
    WavCode=mywavegen(VecCode,'unipolar_nrz', Rb,fs);
    errList=[];
    for tbdepth = tbRange
        errList(tbdepth)=0;
        for it = 1:500
            NoiWavCode=myCanal(WavCode, gain, noiseLvl, BW,fs);
            
            MaWavCode=myMatch('unipolar_nrz',NoiWavCode,Rb,fs);
            index=round((1:length(VecCode))*(fs/Rb));
            rVecCode=round(MaWavCode(index));
            rWavCode=mywavegen(rVecCode,'unipolar_nrz', Rb,fs);
            
            % hold off
            % mywaveplot(WavCode, Rb,fs,'b');
            % hold on
            % mywaveplot(NoiWavCode, Rb,fs,'r');
            % mywaveplot(MaWavCode, Rb,fs,'g');
            % mywaveplot(rWavCode-WavCode-1.5, Rb,fs,'k');
            % hold off
        %%
            rmess = vitdec(rVecCode,trellis,tbdepth,'trunc','hard');
            
            Rmess=reshape(rmess',8,wCount)';
            errList(tbdepth)=errList(tbdepth)+ biterr(tmess,Rmess);
        end
    end
    %%
    errM = errList'/(wCount*8)/500*100;
    errS = std(errList');
    plot(tbRange/max(tbRange)*7.5,errM,'-*','DisplayName', ['code n° ',num2str(jt)]);
    ylabel("Err_{bit} (%)")
end
grid on
legend
RmessStr=char(reshape([bin2dec(char(Rmess+48))';32*ones(1,wCount)],1,wCount*2));

RmessStr
