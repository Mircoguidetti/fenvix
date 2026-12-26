module f16(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 40; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) begin f[39:29] = x[10:0]; f[28:0] = ~x[28:0]; end end endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin begin {t[39:17], t[16:0]} = x + 40'd3; end g = t << 1; end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; if (e) for (i = 0; i < 40; i = i + 1) o[i] = ^(x >> i); else begin o[0] = ^x; for (i = 1; i < 40; i = i + 1) o[i] = o[i-1] ^ x[i]; end endtask
  reg [39:0] h;
  assign w = (g(a,b[0]) == g(a,b[0]));
  always @(posedge clk) begin y <= &f(a ^ q,b[1]); z <= {g(a,b[1]), b}; k(q, b[1], h); q <= h; end
endmodule
