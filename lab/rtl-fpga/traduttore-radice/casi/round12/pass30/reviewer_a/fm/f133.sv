module f133(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end end endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin for (i = 0; i < 100; i = i + 1) t[i] = x[i] ^ e; g = t + x; end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; case (x[1:0]) 2'd0: begin o[99:1] = x[98:0]; o[0:0] = ~x[0:0]; end 2'd1: begin {o[99:65], o[64:0]} = x + 100'd6; end default: o = ~x; endcase endtask
  reg [99:0] h;
  assign w = {f(a ^ q,b[0]), b};
  always @(posedge clk) begin y <= ^f(a ^ q,b[0]); if (b[2]) z <= f(~a,b[1]); k(q, b[1], h); q <= h >> 1; end
endmodule
