module f118(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; begin f[0] = ^x; for (i = 1; i < 12; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin begin t[0] = ^x; for (i = 1; i < 12; i = i + 1) t[i] = t[i-1] ^ x[i]; end g = t; end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; begin begin o[0] = ^x; for (i = 1; i < 12; i = i + 1) o[i] = o[i-1] ^ x[i]; end if (e) begin o[11:10] = x[1:0]; o[9:0] = ~x[9:0]; end end endtask
  reg [11:0] h;
  assign w = (b[0] ? f(~a,1'b1) : a);
  always @(posedge clk) begin y <= g(q,b[1]) * 3; if (b[2]) z <= (f(a,b[0]) > 12'd9); k(q, b[1], h); q <= h >> 1; end
endmodule
