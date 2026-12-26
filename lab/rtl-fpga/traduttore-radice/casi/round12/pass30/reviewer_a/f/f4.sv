module f4(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin {f[23:16], f[15:0]} = x + 24'd2; end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin for (i = 0; i < 24; i = i + 1) t[i] = ^(x >> i); g = ~t; end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 24; i = i + 1) o[i] = x[i] ^ e; 2'd1: begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: begin o[23:4] = x[19:0]; o[3:0] = ~x[3:0]; end endcase endtask
  reg [23:0] h;
  assign w = (b[0] ? g(~a,b[0]) : a);
  always @(posedge clk) begin y <= f(a ^ q,1'b1) * 3; if (b[2]) z <= f(a ^ q,1'b1) / 3; k(q, b[1], h); q <= h + 1; end
endmodule
