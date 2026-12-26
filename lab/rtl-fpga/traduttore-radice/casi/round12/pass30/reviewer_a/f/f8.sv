module f8(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin begin f[23:7] = x[16:0]; f[6:0] = ~x[6:0]; end if (e) for (i = 0; i < 24; i = i + 1) f[i] = x[23-i]; end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin if (e) begin t[23:13] = x[10:0]; t[12:0] = ~x[12:0]; end else for (i = 0; i < 24; i = i + 1) t[i] = ^(x >> i); g = f(t, e); end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; begin begin {o[23:19], o[18:0]} = x + 24'd3; end if (e) begin {o[23:3], o[2:0]} = x + 24'd7; end end endtask
  reg [23:0] h;
  assign w = (f(a,1'b1) > 24'd9);
  always @(posedge clk) begin y <= f(a,b[1]) * 3; if (b[2]) z <= f(~a,1'b1) / 3; k(q, b[1], h); q <= h; end
endmodule
