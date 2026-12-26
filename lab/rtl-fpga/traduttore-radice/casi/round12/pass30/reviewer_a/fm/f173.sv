module f173(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[39:27] = x[12:0]; f[26:0] = ~x[26:0]; end 2'd1: for (i = 0; i < 40; i = i + 1) f[i] = x[i] ^ e; default: f = x; endcase endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin if (e) begin {t[39:10], t[9:0]} = x + 40'd7; end else t = ~x; g = t << 1; end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; if (e) for (i = 0; i < 40; i = i + 1) o[i] = x[i] ^ e; else o = x; endtask
  reg [39:0] h;
  assign w = (g(~a,b[1]) > 40'd9);
  always @(posedge clk) begin y <= g(q,1'b1) >> b[1:0]; if (b[2]) z <= f(a ^ q,b[1]) >> b[1:0]; k(q, b[1], h); q <= h; end
endmodule
