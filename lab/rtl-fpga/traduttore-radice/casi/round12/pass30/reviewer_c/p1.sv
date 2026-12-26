module p1(input [6:0] a, input m, output y);
 function [6:0] f(input [6:0] x, input m); integer k; begin
  if (m) f = x;
  else for (k = 0; k < 7; k = k + 1) f[k] = x[6 - k];
 end endfunction
 assign y = f(a, m) == 7'd5;
endmodule
