clear all

messStr='MASTER UFR-ST UFC';
wCount=length(messStr);
mm=3;
nn=2^mm-1;
kk=nn-mm;
mess=%
mess=%

[H,G] =% hammgen

fs=1e5;
Rb=1e3;
gain=1;
noiseLvl=0.01;
BW=2100;

gfCode=%gf
gfVecCode=%reshape
VecCode=%gfVecCode.x
WavCode=%mywavegen
NoiWavCode=%myCanal
MaWavCode=%myMatch
index=%
rVecCode=round(MaWavCode(index));
rWavCode=%mywavegen

hold off
mywaveplot(WavCode, Rb,fs,'b');
hold on
mywaveplot(NoiWavCode, Rb,fs,'r');
mywaveplot(MaWavCode, Rb,fs,'g');
mywaveplot(rWavCode-WavCode-1.5, Rb,fs,'k');
hold off

reshCode7=% reshape
Rmess=%
Rmess=%reshape
RmessStr=%char,reshape,bin2dec

gfErr=%gf
binErr=%gfErr.x
ErrStr=%

[RmessStr ;ErrStr]

corrCode7 = reshCode7;
for jj=1:length(binErr)
    for ii=1:nn
%
%
        end
    end
end

Cmess=%corrCode7
Cmess=%reshape
CmessStr=%char,reshape,bin2dec

CmessStr
