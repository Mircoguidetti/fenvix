module f47(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; begin begin {f[39:37], f[36:0]} = x + 40'd5; end if (e) begin f[0] = ^x; for (i = 1; i < 40; i = i + 1) f[i] = f[i-1] ^ x[i]; end end endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin begin begin {t[39:3], t[2:0]} = x + 40'd6; end if (e) for (i = 0; i < 40; i = i + 1) t[i] = x[39-i]; end g = t + x; end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; begin for (i = 0; i < 40; i = i + 1) o[i] = x[i] ^ e; if (e) begin {o[39:15], o[14:0]} = x + 40'd3; end end endtask
  reg [39:0] h;
  assign w = g(q,b[0]) >> b[1:0];
  always @(posedge clk) begin y <= $signed(f(a,b[0])); if (b[2]) z <= f(q,1'b1); k(g(a ^ q,1'b1), b[1], h); q <= h + 1; end
endmodule
