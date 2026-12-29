module case_404960240(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; for (i = 0; i < 24; i = i + 1) f[i] = x[23-i]; endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin for (i = 0; i < 24; i = i + 1) t[i] = x[23-i]; g = t << 1; end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; begin begin o[23:9] = x[14:0]; o[8:0] = ~x[8:0]; end if (e) begin o[23:7] = x[16:0]; o[6:0] = ~x[6:0]; end end endtask
  reg [23:0] h;
  assign w = (g(q,b[0]) == f(~a,b[1]));
  always @(posedge clk) begin y <= g(q,b[1]) + 1; if (b[2]) z <= f(q,b[1]) * 3; k(g(q,b[0]), b[1], h); q <= h; end
endmodule
