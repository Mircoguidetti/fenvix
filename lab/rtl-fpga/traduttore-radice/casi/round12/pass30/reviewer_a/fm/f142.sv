module f142(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end end endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin for (i = 0; i < 100; i = i + 1) t[i] = x[99-i]; g = ~t; end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; if (e) for (i = 0; i < 100; i = i + 1) o[i] = x[99-i]; else o = x; endtask
  reg [99:0] h;
  assign w = g(a ^ q,b[0]);
  always @(posedge clk) begin y <= (b[0] ? g(q,b[0]) : a); z <= f(~a,1'b1) >> 1; k(a, b[1], h); q <= h + 1; end
endmodule
