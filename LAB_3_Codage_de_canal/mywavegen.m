function [out,t] = mywavegen(binary_sequence,linecode,arg3,arg4)

%------------------------------------------------------------------------------
%	Set up parameters
%------------------------------------------------------------------------------

if (nargin ~= 4)
   error('this function needs 4 parameters...');
   return;
end
if (nargin == 4),			%  User specified data rate;
    Rb = arg3;
    fs = arg4;		%  Change sampling frequency;
end

Ts = 1/fs;				%  Sampling period
Tb = 1/Rb;				%  Binary data period;

no_binary = length(binary_sequence);	%  Number of bits to be coded
no_sample = no_binary * Tb/Ts;		%  Number of samples to be evaluated
time_t	  = [0:(no_sample-1)] * Ts;	%  Sampling instances
binary_sequence = binary_sequence(:);	%  Make sure we have a column vector.

%------------------------------------------------------------------------------
%	Input consistency control
%		i. input sequence must be binary.
%------------------------------------------------------------------------------

if ( any( abs(binary_sequence)-sign(binary_sequence)) )
   error('Input sequence is not binary')
end

%------------------------------------------------------------------------------
%	Now let us determine the basic pulse shapes and amplitude values
%------------------------------------------------------------------------------

if  strcmp(linecode, 'unipolar_nrz')

    evalpulse = ones(1,fs/Rb);
    b_seq = binary_sequence;

elseif strcmp(linecode, 'unipolar_rz')

    evalpulse = ones(1,fs/Rb);
    evalpulse((fs/Rb/2 + 1):(fs/Rb)) = zeros(1,(fs/Rb-fs/Rb/2));    
    b_seq = binary_sequence;

elseif strcmp(linecode, 'polar_nrz')

    evalpulse = ones(1,fs/Rb);
    b_seq = 2*binary_sequence - ones(size(binary_sequence));

elseif strcmp(linecode, 'polar_rz')

    evalpulse = ones(1,fs/Rb);
    evalpulse((fs/Rb/2 + 1):(fs/Rb)) = zeros(1,(fs/Rb-fs/Rb/2));    
    b_seq = 2*binary_sequence - ones(size(binary_sequence));

elseif strcmp(linecode, 'bipolar_nrz')

    evalpulse = ones(1,fs/Rb);
    for ii = 1:length(binary_sequence)
        b_seq(ii,1) =  binary_sequence(ii) * (-1)^(sum(binary_sequence(1:ii)) - 1);
    end

elseif strcmp(linecode, 'bipolar_rz')

    evalpulse = ones(1,fs/Rb);
    evalpulse((fs/Rb/2 + 1):(fs/Rb)) = zeros(1,(fs/Rb-fs/Rb/2));
    for ii = 1:length(binary_sequence)
        b_seq(ii,1) =  binary_sequence(ii) * (-1)^(sum(binary_sequence(1:ii)) - 1);
    end

elseif strcmp(linecode, 'manchester')

    evalpulse = ones(1,fs/Rb);
    evalpulse(((fs/Rb)./2 + 1):(fs/Rb)) = -ones(1,(fs/Rb-((fs/Rb)./2)));
    b_seq = 2*binary_sequence - ones(size(binary_sequence));
    
elseif strcmp(linecode, 'CMI');
elseif strcmp(linecode, 'AMI');
    
else

    error('Unknown linecode type')

end

%-----------------------------------------------------------------------------%
%				Output routines 			      %
%-----------------------------------------------------------------------------%
    x   = (b_seq * evalpulse)';
    out = x(:);
    if (nargout == 2), t = time_t; end

