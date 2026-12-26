module f59(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin for (i = 0; i < 24; i = i + 1) f[i] = ^(x >> i); if (e) for (i = 0; i < 24; i = i + 1) f[i] = x[i] ^ e; end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin begin {t[23:13], t[12:0]} = x + 24'd7; end g = ~t; end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; case (x[1:0]) 2'd0: begin o[23:19] = x[4:0]; o[18:0] = ~x[18:0]; end 2'd1: begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: begin o[23:17] = x[6:0]; o[16:0] = ~x[16:0]; end endcase endtask
  reg [23:0] h;
  assign w = f(a,b[1]) * 3;
  always @(posedge clk) begin y <= f(a ^ q,b[1]) * 3; if (b[2]) z <= ^g(~a,b[1]); k(g(a ^ q,1'b1), b[1], h); q <= h >> 1; end
endmodule
