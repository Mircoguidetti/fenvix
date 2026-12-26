module f111(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin begin f[23:13] = x[10:0]; f[12:0] = ~x[12:0]; end if (e) begin {f[23:20], f[19:0]} = x + 24'd2; end end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin if (e) begin {t[23:18], t[17:0]} = x + 24'd3; end else t = ~x; g = t << 1; end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; begin begin {o[23:13], o[12:0]} = x + 24'd4; end if (e) begin {o[23:8], o[7:0]} = x + 24'd5; end end endtask
  reg [23:0] h;
  assign w = {4'd0, g(a,b[1])};
  always @(posedge clk) begin y <= g(a,b[1]); if (b[2]) z <= -g(q,b[1]); k(g(a,b[1]), b[1], h); q <= h + 1; end
endmodule
