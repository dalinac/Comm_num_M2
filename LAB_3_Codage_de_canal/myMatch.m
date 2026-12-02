function [out] = myMatch(linecode,in,Rb,fs)

Tb = 1/Rb;
Ts = 1/fs;
no_sample = Tb/Ts;
no_middle = no_sample./2;
n_sample = fs/Rb;
n_middle = n_sample/2;

%----------------------------------------------------------------------------
%	Assign pulse shape based on specified linecode
%----------------------------------------------------------------------------

% basic pulse shape
dig = 1;
if ((strcmp(linecode, 'unipolar_nrz')) | (strcmp(linecode, 'bipolar_nrz')) | ...
    (strcmp(linecode, 'polar_nrz')) )
    g	   = ones(1,fs/Rb);
elseif ((strcmp(linecode,'unipolar_rz')) | (strcmp(linecode,'bipolar_rz')) | ...
    (strcmp(linecode, 'polar_rz')) )
    g      = ones(1,n_sample);
    g((n_middle + 1):(n_sample)) = zeros(1,(n_sample-n_middle));
elseif	( strcmp(linecode, 'manchester') )
    g       = ones(1,no_sample);
    g((no_middle + 1):(no_sample)) = -ones(1,(no_sample-no_middle));

else
    error('unknown linecode');
end

%----------------------------------------------------------------------------
%	Generate the filter impulse response
%----------------------------------------------------------------------------

h   = g(length(g):-1:1);	% impulse response of the matched filter

%----------------------------------------------------------------------------
%	Output routine: [output] = [input] * [impulse response]
%----------------------------------------------------------------------------

    out = conv(h,in)*Ts/Tb;
    out = [out(:)' 0];
