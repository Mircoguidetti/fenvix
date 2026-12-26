module f140(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 11; i = i + 1) f[i] = x[i] ^ e; 2'd1: for (i = 0; i < 11; i = i + 1) f[i] = x[10-i]; default: f = ~x; endcase endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin begin begin {t[10:5], t[4:0]} = x + 11'd0; end if (e) begin t[10:4] = x[6:0]; t[3:0] = ~x[3:0]; end end g = ~t; end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; if (e) begin {o[10:8], o[7:0]} = x + 11'd4; end else o = x; endtask
  reg [10:0] h;
  assign w = g(q,b[0]) >> 1;
  always @(posedge clk) begin y <= &g(a,1'b1); if (b[2]) z <= -f(a ^ q,b[1]); k(q, b[1], h); q <= h >> 1; end
endmodule
