function myeyediag(x,Rb,fs,kk,colori)

%------------------------------------------------------------------------------

if (nargin < 4)
   kk = 0;
end


Tb = 1/Rb;
Ts = 1/fs;

%------------------------------------------------------------------------------

no_eye     = 2;					% No. of eye diagrams
no_sample  = Tb/Ts;				% No. of samples per period
tot_sample = length(x);				% Total no. of samples
no_block   = fix(tot_sample/(no_eye*no_sample));% No. of blocks of no_samples
if(no_block > 150) no_block = 150; end
if(no_block < 2)
   error('not enough input data');
end

index      = [1:(no_eye*no_sample)];		% index for selecting input
t_time     = Ts * [0:no_eye*no_sample];		% time for displaying EYE
time       = Ts * [1:no_eye*no_sample];
amplitude  = max(abs(x));

%------------------------------------------------------------------------------

foo = x;
foo(x ==  amplitude) = zeros(length(x(x == amplitude)),1);
foo(x == -amplitude) = zeros(length(x(x == -amplitude)),1);
flag = mean(abs(foo));

%------------------------------------------------------------------------------

if(flag == 0)
   
   [xx,yy]=stair(time,x(index));  
   foo = zeros(length(yy), no_block);
   foo(:,1) = yy;
   for k = 2:(no_block)
       index = index + (no_eye*no_sample);
       [xx,foo(:,k)]=stair(time,x(index));
   end

   if (nargin == 1)
       plot(xx,foo,colori); ...
       axis([0 max(t_time) -1.25*amplitude 1.25*amplitude]), ...
       xlabel('Time [sec]'),  ...
       grid on,               ...
       title('EYE DIAGRAM');
   else
       plot(xx,foo(:,1),colori); ...
       axis([0 max(t_time) -1.25*amplitude 1.25*amplitude]), ...
       xlabel('Time [sec]'),  ...
       grid on,               ...
       title('EYE DIAGRAM');  ...
	   hold on
       for k = 2:no_block
          if (kk < 0)
             pause; 
          else 
             pause(min(kk,5));
          end
	      plot(xx, foo(:,k),colori);
	   end
   end

   plot(xx,foo,colori); ...
   axis([0 max(t_time) -1.25*amplitude 1.25*amplitude]), ...
   xlabel('Time [sec]'),  ...
   grid on,               ...
   title('EYE DIAGRAM');

else

   slope = x(2) - x(1);        % estimate the first value
   first = x(1) - slope;       % of the input waveform
   if(((first < 0) & (x(1)>0)) | ((first>0) & (x(1)<0))) first = 0; end
   y = x(index);
   plot(t_time,[first y(:).'],colori), ...
   grid on,               ...
   xlabel('Time [sec]'),  ...
   title('EYE DIAGRAM'),  ...
   hold on
   maxindex = max(index);

   foo = zeros((no_eye*no_sample), no_block-1);
   foo(:) = x( (no_eye*no_sample)+1 : no_block*no_eye*no_sample );
   first_row = foo(no_eye*no_sample,:);
   first_row = [x(maxindex) first_row(1:no_block-2)];
   foo = [first_row;  foo];

   if (nargin == 1)
       plot(t_time, foo,colori);
   else
       for k = 1:(no_block-1)
          if (kk < 0)
             pause; 
          else 
             pause(min(kk,5));
          end
	      plot(t_time, foo(:,k),colori);
	   end
   end

end

hold off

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

