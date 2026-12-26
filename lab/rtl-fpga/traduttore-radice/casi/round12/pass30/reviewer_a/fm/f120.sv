module f120(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin for (i = 0; i < 24; i = i + 1) f[i] = x[23-i]; if (e) begin f[23:9] = x[14:0]; f[8:0] = ~x[8:0]; end end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: for (i = 0; i < 24; i = i + 1) t[i] = x[i] ^ e; default: t = x + 1; endcase g = t + x; end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; if (e) begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end else o = x + 1; endtask
  reg [23:0] h;
  assign w = f(~a,1'b1);
  always @(posedge clk) begin y <= g(q,b[1]); if (b[2]) z <= (g(a ^ q,1'b1) > 24'd9); k(q, b[1], h); q <= h >> 1; end
endmodule
