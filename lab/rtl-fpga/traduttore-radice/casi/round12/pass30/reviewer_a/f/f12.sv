module f12(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[99:49] = x[50:0]; f[48:0] = ~x[48:0]; end 2'd1: for (i = 0; i < 100; i = i + 1) f[i] = ^(x >> i); default: begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end endcase endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin begin begin t[99:72] = x[27:0]; t[71:0] = ~x[71:0]; end if (e) for (i = 0; i < 100; i = i + 1) t[i] = x[i] ^ e; end g = t ^ (t >> 1); end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; begin begin o[0] = ^x; for (i = 1; i < 100; i = i + 1) o[i] = o[i-1] ^ x[i]; end if (e) begin o[0] = ^x; for (i = 1; i < 100; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [99:0] h;
  assign w = &f(~a,b[0]);
  always @(posedge clk) begin y <= f(a,b[1]) - g(~a,1'b1); z <= ^f(~a,1'b1); k(f(a,b[0]), b[1], h); q <= h; end
endmodule
