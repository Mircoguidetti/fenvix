module f35(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[39:19] = x[20:0]; f[18:0] = ~x[18:0]; end 2'd1: begin {f[39:17], f[16:0]} = x + 40'd0; end default: begin f[0] = ^x; for (i = 1; i < 40; i = i + 1) f[i] = f[i-1] ^ x[i]; end endcase endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin begin t[0] = ^x; for (i = 1; i < 40; i = i + 1) t[i] = t[i-1] ^ x[i]; end g = ~t; end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; for (i = 0; i < 40; i = i + 1) o[i] = ^(x >> i); endtask
  reg [39:0] h;
  assign w = f(a ^ q,1'b1) >> 1;
  always @(posedge clk) begin y <= g(~a,1'b1) * 3; z <= g(q,b[1]); k(q, b[1], h); q <= h >> 1; end
endmodule
