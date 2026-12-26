module f132(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function [69:0] f(input [69:0] x, input e); integer i; begin for (i = 0; i < 70; i = i + 1) f[i] = x[69-i]; if (e) begin f[0] = ^x; for (i = 1; i < 70; i = i + 1) f[i] = f[i-1] ^ x[i]; end end endfunction
  function [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin t[69:58] = x[11:0]; t[57:0] = ~x[57:0]; end g = t + x; end endfunction
  task k(input [69:0] x, input e, output [69:0] o); integer i; if (e) begin {o[69:22], o[21:0]} = x + 70'd6; end else o = ~x; endtask
  reg [69:0] h;
  assign w = (b[0] ? g(a ^ q,b[1]) : a);
  always @(posedge clk) begin y <= f(~a,b[1]) + 1; if (b[2]) z <= ^f(a,b[1]); k(q, b[1], h); q <= h >> 1; end
endmodule
