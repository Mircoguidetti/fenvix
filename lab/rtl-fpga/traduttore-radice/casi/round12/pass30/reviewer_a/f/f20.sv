module f20(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; begin f[0] = ^x; for (i = 1; i < 12; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin if (e) for (i = 0; i < 12; i = i + 1) t[i] = ^(x >> i); else for (i = 0; i < 12; i = i + 1) t[i] = x[11-i]; g = t + x; end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; begin begin {o[11:7], o[6:0]} = x + 12'd3; end if (e) begin o[11:6] = x[5:0]; o[5:0] = ~x[5:0]; end end endtask
  reg [11:0] h;
  assign w = $signed(g(a ^ q,b[1]));
  always @(posedge clk) begin y <= (f(~a,b[0]) > 12'd9); z <= (f(a,b[1]) == f(~a,1'b1)); k(g(~a,1'b1), b[1], h); q <= h; end
endmodule
