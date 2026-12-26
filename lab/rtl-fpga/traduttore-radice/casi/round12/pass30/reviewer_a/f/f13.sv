module f13(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function [36:0] f(input [36:0] x, input e); integer i; if (e) begin f[36:10] = x[26:0]; f[9:0] = ~x[9:0]; end else begin f[36:12] = x[24:0]; f[11:0] = ~x[11:0]; end endfunction
  function [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin if (e) for (i = 0; i < 37; i = i + 1) t[i] = x[36-i]; else begin t[0] = ^x; for (i = 1; i < 37; i = i + 1) t[i] = t[i-1] ^ x[i]; end g = f(t, e); end endfunction
  task k(input [36:0] x, input e, output [36:0] o); integer i; if (e) for (i = 0; i < 37; i = i + 1) o[i] = x[36-i]; else for (i = 0; i < 37; i = i + 1) o[i] = ^(x >> i); endtask
  reg [36:0] h;
  assign w = g(~a,b[1]) - g(a ^ q,b[1]);
  always @(posedge clk) begin y <= f(a ^ q,1'b1) / 3; z <= (g(~a,b[0]) > 37'd9); k(q, b[1], h); q <= h >> 1; end
endmodule
