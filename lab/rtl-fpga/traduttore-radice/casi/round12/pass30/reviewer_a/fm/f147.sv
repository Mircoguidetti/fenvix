module f147(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; begin begin {f[11:3], f[2:0]} = x + 12'd4; end if (e) begin {f[11:8], f[7:0]} = x + 12'd1; end end endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 12; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin {t[11:6], t[5:0]} = x + 12'd5; end end g = t + x; end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; if (e) begin o[11:4] = x[7:0]; o[3:0] = ~x[3:0]; end else o = x; endtask
  reg [11:0] h;
  assign w = g(~a,1'b1) >> 1;
  always @(posedge clk) begin y <= g(a ^ q,b[1]) % 7; z <= f(~a,b[0]) + 1; k(f(~a,b[0]), b[1], h); q <= h; end
endmodule
