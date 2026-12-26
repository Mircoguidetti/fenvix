module f46(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; begin f[10:9] = x[1:0]; f[8:0] = ~x[8:0]; end endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin if (e) for (i = 0; i < 11; i = i + 1) t[i] = x[10-i]; else begin t[0] = ^x; for (i = 1; i < 11; i = i + 1) t[i] = t[i-1] ^ x[i]; end g = t; end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; if (e) begin o[0] = ^x; for (i = 1; i < 11; i = i + 1) o[i] = o[i-1] ^ x[i]; end else begin o[0] = ^x; for (i = 1; i < 11; i = i + 1) o[i] = o[i-1] ^ x[i]; end endtask
  reg [10:0] h;
  assign w = g(q,b[1]);
  always @(posedge clk) begin y <= (b[0] ? f(q,b[0]) : a); z <= $signed(g(q,b[1])); k(a, b[1], h); q <= h; end
endmodule
