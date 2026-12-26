module f123(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; begin {f[4:3], f[2:0]} = x + 5'd1; end endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin begin {t[4:3], t[2:0]} = x + 5'd5; end g = t; end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; if (e) begin o[4:3] = x[1:0]; o[2:0] = ~x[2:0]; end else o = x + 1; endtask
  reg [4:0] h;
  assign w = f(~a,b[0]) - g(a,b[0]);
  always @(posedge clk) begin y <= -g(a,b[0]); if (b[2]) z <= &g(a,b[1]); k(g(q,1'b1), b[1], h); q <= h; end
endmodule
