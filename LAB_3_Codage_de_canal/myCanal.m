function [out, t] = myCanal(x,gain,noise_power,bandwidth,fs)
f=bandwidth;
%----------------------------------------------------------------------------
ripple = 0.1; % Allowable ripple, in decibels
filt_order = 8; % Filter order
fpoints = 256; % Used to display channel response
Ts = 1/fs; % Sampling period;
no_sample = length(x); % Number of input samples;
time_t = [0:(no_sample-1)]*Ts; % instances where the samples defined;
if (gain < 0), error('GAIN must be a non-negative parameter.'); end
%----------------------------------------------------------------------------
if (length(f) == 1) % Low-pass type channel
fc = f;
passband = [fc]/(fs/2);
if ( fc >= fs/2 )
fprintf('Cut-off frequency must be less than %6.2f [kHz].\n', fs/2000 );
error('');
end
elseif (length(f) == 2) % Band-pass type channel
fl = min(f); fu = max(f);
passband = [fl, fu]/(fs/2);
if ( fu >= fs/2 )
fprintf('Upper cut-off frequency must be less than %6.2f [kHz].\n', fs/2000 );
error('');
end
end
%----------------------------------------------------------------------------
Td = 0; % To simplify let delay time Td=0, you can modify by adding
% Td as the last argument to CHANNEL function.
[Bc,Ac] = cheby1(filt_order, ripple, passband);
delay = fix(Td/Ts); % required time delay
Bc = [zeros(1,delay) Bc]; % modify numerator for "delay"
Bc = sqrt(gain) * Bc; % modify numerator for "gain"
x = [x(:)' zeros(1,delay)];
%----------------------------------------------------------------------------
if (nargout == 0)
f = fs/(2*fpoints) * (0:fpoints-1);
Hc = freqz(Bc,Ac,fpoints);
mag = abs(Hc);
phase = angle(Hc);
subplot(121), plot( f, 20*log10(mag) ),
title('Magnitude response'),
xlabel('Frequency (Hz)'),ylabel('Mag [dB]'), grid on;
subplot(122), plot( f, unwrap(phase) ),
title('Phase response'),
xlabel('Frequency (Hz)'),ylabel('Phase'), grid on;
else
y = filter(Bc,Ac,x);
r = randn(size(y));
out = y + sqrt(noise_power)*r;
if( nargout == 2), t = time_t; end
end

