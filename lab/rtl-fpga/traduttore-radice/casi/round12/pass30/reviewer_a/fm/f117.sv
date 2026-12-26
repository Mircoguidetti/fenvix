module f117(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; if (e) begin f[23:13] = x[10:0]; f[12:0] = ~x[12:0]; end else f = ~x; endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin begin for (i = 0; i < 24; i = i + 1) t[i] = x[i] ^ e; if (e) begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end end g = f(t, e); end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; begin o[23:12] = x[11:0]; o[11:0] = ~x[11:0]; end endtask
  reg [23:0] h;
  assign w = g(a,b[0]) >> 1;
  always @(posedge clk) begin y <= g(~a,1'b1) >> 1; if (b[2]) z <= (f(a,1'b1) > 24'd9); k(g(a ^ q,b[1]), b[1], h); q <= h; end
endmodule
