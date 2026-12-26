module f134(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function automatic [99:0] f(input [99:0] x, input e); integer i; if (e) begin f[99:4] = x[95:0]; f[3:0] = ~x[3:0]; end else f = 0; endfunction
  function automatic [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin begin {t[99:29], t[28:0]} = x + 100'd7; end g = t ^ (t >> 1); end endfunction
  task automatic k(input [99:0] x, input e, output [99:0] o); integer i; begin for (i = 0; i < 100; i = i + 1) o[i] = ^(x >> i); if (e) begin o[0] = ^x; for (i = 1; i < 100; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [99:0] h;
  assign w = &f(a ^ q,1'b1);
  always @(posedge clk) begin y <= $signed(g(a ^ q,1'b1)); z <= f(a,b[0]) >> b[1:0]; k(a, b[1], h); q <= h; end
endmodule
