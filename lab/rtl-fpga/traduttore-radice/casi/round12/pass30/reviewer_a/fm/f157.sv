module f157(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; if (e) for (i = 0; i < 100; i = i + 1) f[i] = ^(x >> i); else f = x + 1; endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin if (e) begin t[0] = ^x; for (i = 1; i < 100; i = i + 1) t[i] = t[i-1] ^ x[i]; end else t = x; g = t ^ (t >> 1); end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; if (e) for (i = 0; i < 100; i = i + 1) o[i] = x[99-i]; else o = 0; endtask
  reg [99:0] h;
  assign w = {4'd0, g(q,b[1])};
  always @(posedge clk) begin y <= g(a ^ q,b[1]) + 1; z <= -f(a,1'b1); k(f(a ^ q,b[1]), b[1], h); q <= h >> 1; end
endmodule
