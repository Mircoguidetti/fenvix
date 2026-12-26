module f52(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function [36:0] f(input [36:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 37; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) for (i = 0; i < 37; i = i + 1) f[i] = x[36-i]; end endfunction
  function [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin begin begin t[36:23] = x[13:0]; t[22:0] = ~x[22:0]; end if (e) begin {t[36:1], t[0:0]} = x + 37'd0; end end g = ~t; end endfunction
  task k(input [36:0] x, input e, output [36:0] o); integer i; begin begin {o[36:1], o[0:0]} = x + 37'd3; end if (e) for (i = 0; i < 37; i = i + 1) o[i] = x[36-i]; end endtask
  reg [36:0] h;
  assign w = ^g(~a,1'b1);
  always @(posedge clk) begin y <= f(q,1'b1) * 3; if (b[2]) z <= &f(q,1'b1); k(a, b[1], h); q <= h >> 1; end
endmodule
