module f175(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; begin f[99:33] = x[66:0]; f[32:0] = ~x[32:0]; end endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin begin {t[99:66], t[65:0]} = x + 100'd7; end g = f(t, e); end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; begin o[0] = ^x; for (i = 1; i < 100; i = i + 1) o[i] = o[i-1] ^ x[i]; end endtask
  reg [99:0] h;
  assign w = (b[0] ? f(a ^ q,b[0]) : a);
  always @(posedge clk) begin y <= g(q,b[0]) >> b[1:0]; if (b[2]) z <= g(q,1'b1) * 3; k(a, b[1], h); q <= h + 1; end
endmodule
