module f41(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function [69:0] f(input [69:0] x, input e); integer i; if (e) begin f[69:50] = x[19:0]; f[49:0] = ~x[49:0]; end else begin f[0] = ^x; for (i = 1; i < 70; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin for (i = 0; i < 70; i = i + 1) t[i] = x[i] ^ e; if (e) for (i = 0; i < 70; i = i + 1) t[i] = x[69-i]; end g = t ^ (t >> 1); end endfunction
  task k(input [69:0] x, input e, output [69:0] o); integer i; case (x[1:0]) 2'd0: begin o[69:33] = x[36:0]; o[32:0] = ~x[32:0]; end 2'd1: for (i = 0; i < 70; i = i + 1) o[i] = x[i] ^ e; default: for (i = 0; i < 70; i = i + 1) o[i] = ^(x >> i); endcase endtask
  reg [69:0] h;
  assign w = {f(a,1'b1), b};
  always @(posedge clk) begin y <= f(a,b[1]) + 1; if (b[2]) z <= g(~a,b[0]); k(q, b[1], h); q <= h >> 1; end
endmodule
