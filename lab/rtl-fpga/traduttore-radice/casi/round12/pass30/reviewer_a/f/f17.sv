module f17(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function [69:0] f(input [69:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[0] = ^x; for (i = 1; i < 70; i = i + 1) f[i] = f[i-1] ^ x[i]; end 2'd1: begin f[0] = ^x; for (i = 1; i < 70; i = i + 1) f[i] = f[i-1] ^ x[i]; end default: for (i = 0; i < 70; i = i + 1) f[i] = ^(x >> i); endcase endfunction
  function [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end end g = t ^ (t >> 1); end endfunction
  task k(input [69:0] x, input e, output [69:0] o); integer i; begin o[69:26] = x[43:0]; o[25:0] = ~x[25:0]; end endtask
  reg [69:0] h;
  assign w = -f(~a,b[1]);
  always @(posedge clk) begin y <= (b[0] ? f(q,1'b1) : a); z <= &g(a ^ q,1'b1); k(a, b[1], h); q <= h; end
endmodule
