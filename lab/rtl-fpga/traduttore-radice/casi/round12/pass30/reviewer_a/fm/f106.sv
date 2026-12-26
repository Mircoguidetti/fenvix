module f106(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; begin for (i = 0; i < 100; i = i + 1) f[i] = x[99-i]; if (e) begin f[99:64] = x[35:0]; f[63:0] = ~x[63:0]; end end endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin case (x[1:0]) 2'd0: begin {t[99:58], t[57:0]} = x + 100'd4; end 2'd1: begin t[99:96] = x[3:0]; t[95:0] = ~x[95:0]; end default: t = 0; endcase g = t + x; end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; begin begin o[99:24] = x[75:0]; o[23:0] = ~x[23:0]; end if (e) begin o[0] = ^x; for (i = 1; i < 100; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [99:0] h;
  assign w = g(a ^ q,b[0]) * 3;
  always @(posedge clk) begin y <= f(a,1'b1); if (b[2]) z <= {g(q,b[1]), b}; k(f(~a,b[1]), b[1], h); q <= h >> 1; end
endmodule
