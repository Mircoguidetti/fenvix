module f158(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin {f[23:19], f[18:0]} = x + 24'd5; end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin begin for (i = 0; i < 24; i = i + 1) t[i] = x[23-i]; if (e) for (i = 0; i < 24; i = i + 1) t[i] = ^(x >> i); end g = t; end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; for (i = 0; i < 24; i = i + 1) o[i] = x[i] ^ e; endtask
  reg [23:0] h;
  assign w = g(a,b[0]) - f(a,b[1]);
  always @(posedge clk) begin y <= f(~a,b[0]) - g(a ^ q,b[1]); if (b[2]) z <= f(a ^ q,b[1]) + 1; k(q, b[1], h); q <= h >> 1; end
endmodule
