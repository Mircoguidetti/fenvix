module f38(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function [69:0] f(input [69:0] x, input e); integer i; for (i = 0; i < 70; i = i + 1) f[i] = x[i] ^ e; endfunction
  function [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin t[69:45] = x[24:0]; t[44:0] = ~x[44:0]; end end g = t + x; end endfunction
  task k(input [69:0] x, input e, output [69:0] o); integer i; case (x[1:0]) 2'd0: begin o[0] = ^x; for (i = 1; i < 70; i = i + 1) o[i] = o[i-1] ^ x[i]; end 2'd1: begin {o[69:52], o[51:0]} = x + 70'd3; end default: for (i = 0; i < 70; i = i + 1) o[i] = ^(x >> i); endcase endtask
  reg [69:0] h;
  assign w = -f(q,1'b1);
  always @(posedge clk) begin y <= f(a ^ q,b[0]) >> 1; if (b[2]) z <= g(q,b[1]) >> 1; k(g(a,b[0]), b[1], h); q <= h >> 1; end
endmodule
