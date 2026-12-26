module f23(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function [36:0] f(input [36:0] x, input e); integer i; begin f[0] = ^x; for (i = 1; i < 37; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 37; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin t[36:18] = x[18:0]; t[17:0] = ~x[17:0]; end end g = f(t, e); end endfunction
  task k(input [36:0] x, input e, output [36:0] o); integer i; begin o[36:30] = x[6:0]; o[29:0] = ~x[29:0]; end endtask
  reg [36:0] h;
  assign w = f(a,b[0]) >> b[1:0];
  always @(posedge clk) begin y <= (f(a ^ q,1'b1) == f(~a,1'b1)); if (b[2]) z <= f(q,b[0]); k(a, b[1], h); q <= h + 1; end
endmodule
