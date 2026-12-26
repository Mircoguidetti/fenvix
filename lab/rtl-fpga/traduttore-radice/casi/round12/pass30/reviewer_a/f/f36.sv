module f36(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; begin f[0] = ^x; for (i = 1; i < 40; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin begin t[39:16] = x[23:0]; t[15:0] = ~x[15:0]; end g = t + x; end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; begin begin o[0] = ^x; for (i = 1; i < 40; i = i + 1) o[i] = o[i-1] ^ x[i]; end if (e) begin o[0] = ^x; for (i = 1; i < 40; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [39:0] h;
  assign w = {4'd0, f(q,b[1])};
  always @(posedge clk) begin y <= ^g(~a,1'b1); if (b[2]) z <= &f(~a,b[1]); k(g(a ^ q,b[1]), b[1], h); q <= h + 1; end
endmodule
