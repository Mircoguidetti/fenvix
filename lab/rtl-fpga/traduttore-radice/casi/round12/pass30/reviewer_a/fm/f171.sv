module f171(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function [69:0] f(input [69:0] x, input e); integer i; begin {f[69:23], f[22:0]} = x + 70'd6; end endfunction
  function [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: begin t[69:23] = x[46:0]; t[22:0] = ~x[22:0]; end default: t = ~x; endcase g = t ^ (t >> 1); end endfunction
  task k(input [69:0] x, input e, output [69:0] o); integer i; if (e) begin o[69:25] = x[44:0]; o[24:0] = ~x[24:0]; end else o = x; endtask
  reg [69:0] h;
  assign w = -f(a,1'b1);
  always @(posedge clk) begin y <= f(~a,1'b1) >> 1; z <= f(a ^ q,b[1]); k(g(q,1'b1), b[1], h); q <= h; end
endmodule
