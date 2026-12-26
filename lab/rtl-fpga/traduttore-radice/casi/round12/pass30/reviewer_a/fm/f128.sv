module f128(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[23:16] = x[7:0]; f[15:0] = ~x[15:0]; end 2'd1: for (i = 0; i < 24; i = i + 1) f[i] = ^(x >> i); default: f = x + 1; endcase endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin case (x[1:0]) 2'd0: for (i = 0; i < 24; i = i + 1) t[i] = x[23-i]; 2'd1: begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end default: t = x; endcase g = t << 1; end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; begin begin o[23:13] = x[10:0]; o[12:0] = ~x[12:0]; end if (e) begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [23:0] h;
  assign w = g(q,b[1]);
  always @(posedge clk) begin y <= f(~a,b[0]) % 7; if (b[2]) z <= (f(q,1'b1) > 24'd9); k(g(q,b[1]), b[1], h); q <= h; end
endmodule
