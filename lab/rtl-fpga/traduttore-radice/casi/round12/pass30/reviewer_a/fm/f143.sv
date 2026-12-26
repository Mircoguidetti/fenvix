module f143(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; begin f[11:3] = x[8:0]; f[2:0] = ~x[2:0]; end endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin if (e) for (i = 0; i < 12; i = i + 1) t[i] = ^(x >> i); else t = ~x; g = ~t; end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; if (e) for (i = 0; i < 12; i = i + 1) o[i] = ^(x >> i); else o = 0; endtask
  reg [11:0] h;
  assign w = (b[0] ? f(a ^ q,1'b1) : a);
  always @(posedge clk) begin y <= -g(~a,b[1]); z <= ^f(a,1'b1); k(g(~a,1'b1), b[1], h); q <= h >> 1; end
endmodule
