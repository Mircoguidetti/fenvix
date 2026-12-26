module f163(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function automatic [99:0] f(input [99:0] x, input e); integer i; if (e) begin {f[99:37], f[36:0]} = x + 100'd3; end else f = x + 1; endfunction
  function automatic [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin if (e) begin t[0] = ^x; for (i = 1; i < 100; i = i + 1) t[i] = t[i-1] ^ x[i]; end else t = ~x; g = t ^ (t >> 1); end endfunction
  task automatic k(input [99:0] x, input e, output [99:0] o); integer i; for (i = 0; i < 100; i = i + 1) o[i] = x[99-i]; endtask
  reg [99:0] h;
  assign w = {f(a,b[1]), b};
  always @(posedge clk) begin y <= f(a ^ q,1'b1); if (b[2]) z <= f(a,b[0]); k(a, b[1], h); q <= h >> 1; end
endmodule
