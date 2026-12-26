module f138(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 24; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) begin f[0] = ^x; for (i = 1; i < 24; i = i + 1) f[i] = f[i-1] ^ x[i]; end end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin if (e) begin t[23:15] = x[8:0]; t[14:0] = ~x[14:0]; end else t = ~x; g = t + x; end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; if (e) for (i = 0; i < 24; i = i + 1) o[i] = ^(x >> i); else o = x; endtask
  reg [23:0] h;
  assign w = {f(~a,b[0]), b};
  always @(posedge clk) begin y <= g(q,1'b1); if (b[2]) z <= f(a,b[0]) - f(q,b[0]); k(a, b[1], h); q <= h + 1; end
endmodule
