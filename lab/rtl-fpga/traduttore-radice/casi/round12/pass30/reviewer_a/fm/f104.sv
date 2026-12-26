module f104(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; if (e) begin {f[4:3], f[2:0]} = x + 5'd0; end else f = ~x; endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin begin t[4:1] = x[3:0]; t[0:0] = ~x[0:0]; end g = t ^ (t >> 1); end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; for (i = 0; i < 5; i = i + 1) o[i] = ^(x >> i); endtask
  reg [4:0] h;
  assign w = f(~a,1'b1) + 1;
  always @(posedge clk) begin y <= {4'd0, g(q,1'b1)}; z <= g(q,b[1]) / 3; k(a, b[1], h); q <= h + 1; end
endmodule
