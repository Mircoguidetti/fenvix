module f144(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; begin for (i = 0; i < 100; i = i + 1) f[i] = x[99-i]; if (e) begin {f[99:12], f[11:0]} = x + 100'd6; end end endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin begin begin t[99:60] = x[39:0]; t[59:0] = ~x[59:0]; end if (e) begin t[99:29] = x[70:0]; t[28:0] = ~x[28:0]; end end g = f(t, e); end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; begin {o[99:16], o[15:0]} = x + 100'd3; end endtask
  reg [99:0] h;
  assign w = $signed(g(~a,1'b1));
  always @(posedge clk) begin y <= (g(a,b[1]) > 100'd9); z <= g(q,1'b1) >> b[1:0]; k(g(a,b[1]), b[1], h); q <= h; end
endmodule
