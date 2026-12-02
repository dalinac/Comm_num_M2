function mywaveplot(in,Rb,fs,colori)


binary_data_period = 1/Rb;
Ts = 1/fs;

in = in(:);
no_sample = length(in);				% Number of input samples
amplitude = max(abs(in));			% Maximum input value
if(amplitude == 0) amplitude = 1; end
time      = [1:(no_sample)]*Ts;	    % Default sampling instances


foo = in;
foo(in ==  amplitude) = zeros(length(in(in ==  amplitude)),1);
foo(in == -amplitude) = zeros(length(in(in == -amplitude)),1);
flag = mean(abs(foo));



if (flag == 0)    % check whether the input is a digital signal

   ax = [min(time) max(time) -2*amplitude 2*amplitude];

   if(no_sample <= 2*10)	
     ax = [-2*Ts 2*binary_data_period -2*amplitude 2*amplitude];
     tax = [-2*Ts:Ts:2*binary_data_period];
     line = zeros(1,length(tax));
     idx=find( ~((tax>max(time)) | (tax<min(time))) );
     line(idx) = in;
     stair(tax,line);
     xlabel('Time [sec]'),  ...
     ylabel('V'),           ...
     grid on,               ...
     if( strcmp(get(gca,'XLimMode'),'auto') ), axis( ax ), end
   else
     stair(time,in),        ...
     xlabel('Time [sec]'),  ...
     ylabel('V'),           ...
     grid on,               ...
     if( strcmp(get(gca,'XLimMode'),'auto') ), axis( ax ), end
     %axis( ax )
   end


elseif (flag ~= 0)

   time = [0 time];
   ax = [min(time) max(time) -2*amplitude 2*amplitude];
   slope = in(2)- in(1);     % estimate the first point of the 
   first = in(1) - slope;    % input waveform
   if(((first < 0) & (in(1)>0)) | ((first>0) & (in(1)<0))) first = 0; end   
   in = [first;in]; 

   if(no_sample <= 2*10)
      ax = [-2*Ts 2*binary_data_period -2*amplitude 2*amplitude];
      tax = [-2*Ts:Ts:2*binary_data_period];
      line = zeros(1,length(tax));
      idx=find( ~((tax>max(time)) | (tax<min(time))) );
      line(idx) = in;
      plot(tax,line,colori),        ...
      xlabel('Time [sec]'),  ...
      ylabel('V'),           ...
      grid on,               ...
     if( strcmp(get(gca,'XLimMode'),'auto') ), axis( ax ), end
     %axis( ax )
   else
      plot(time,in,colori),         ...
	  xlabel('Time [sec]'),  ...
      ylabel('V'),           ...
      grid on,               ...
     if( strcmp(get(gca,'XLimMode'),'auto') ), axis( ax ), end
     %axis( ax )
   end

end

function [xo,yo] = stair(x,y)
            
n = length(x);
if nargin == 1
	y = x;
	x = 1:n;
end
delta = (max(x) - min(x)) / (n-1);
nn = 2*n;
yy = zeros(nn+2,1);
xx = yy;
%t = x(:)';
t = x(:)' - delta;
xx(1:2:nn) = t;
xx(2:2:nn) = t;
xx(nn+1:nn+2) = t(n) + [delta;delta];
yy(2:2:nn) = y;
yy(3:2:nn+1) = y;
if nargout == 0
	plot(xx,yy)
else
	xo = xx;
	yo = yy;
end

