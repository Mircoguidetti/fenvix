module f131(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; begin {f[39:19], f[18:0]} = x + 40'd0; end endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin begin for (i = 0; i < 40; i = i + 1) t[i] = x[i] ^ e; if (e) for (i = 0; i < 40; i = i + 1) t[i] = x[39-i]; end g = t << 1; end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; begin begin {o[39:13], o[12:0]} = x + 40'd3; end if (e) for (i = 0; i < 40; i = i + 1) o[i] = ^(x >> i); end endtask
  reg [39:0] h;
  assign w = f(q,1'b1) * 3;
  always @(posedge clk) begin y <= -f(a,b[0]); if (b[2]) z <= f(~a,b[1]) * 3; k(g(~a,b[1]), b[1], h); q <= h + 1; end
endmodule
