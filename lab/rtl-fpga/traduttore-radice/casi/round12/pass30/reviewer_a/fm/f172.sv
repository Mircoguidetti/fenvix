module f172(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; if (e) begin f[0] = ^x; for (i = 1; i < 40; i = i + 1) f[i] = f[i-1] ^ x[i]; end else f = x; endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin begin begin {t[39:36], t[35:0]} = x + 40'd7; end if (e) begin t[39:37] = x[2:0]; t[36:0] = ~x[36:0]; end end g = t << 1; end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; begin {o[39:20], o[19:0]} = x + 40'd1; end endtask
  reg [39:0] h;
  assign w = g(a,1'b1) - g(a ^ q,b[1]);
  always @(posedge clk) begin y <= -f(~a,b[1]); if (b[2]) z <= g(a,b[1]) % 7; k(f(q,b[1]), b[1], h); q <= h + 1; end
endmodule
