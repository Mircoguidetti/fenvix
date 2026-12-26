module f159(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function [69:0] f(input [69:0] x, input e); integer i; begin begin f[69:67] = x[2:0]; f[66:0] = ~x[66:0]; end if (e) begin f[69:25] = x[44:0]; f[24:0] = ~x[24:0]; end end endfunction
  function [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin {t[69:49], t[48:0]} = x + 70'd0; end g = t + x; end endfunction
  task k(input [69:0] x, input e, output [69:0] o); integer i; begin begin o[69:61] = x[8:0]; o[60:0] = ~x[60:0]; end if (e) begin {o[69:38], o[37:0]} = x + 70'd5; end end endtask
  reg [69:0] h;
  assign w = g(a ^ q,b[0]) + 1;
  always @(posedge clk) begin y <= (f(~a,b[1]) > 70'd9); if (b[2]) z <= (b[0] ? f(a,b[0]) : a); k(f(a ^ q,b[0]), b[1], h); q <= h >> 1; end
endmodule
