module f7(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; begin for (i = 0; i < 40; i = i + 1) f[i] = x[i] ^ e; if (e) for (i = 0; i < 40; i = i + 1) f[i] = x[i] ^ e; end endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin begin t[39:3] = x[36:0]; t[2:0] = ~x[2:0]; end g = t; end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; begin begin {o[39:5], o[4:0]} = x + 40'd3; end if (e) for (i = 0; i < 40; i = i + 1) o[i] = ^(x >> i); end endtask
  reg [39:0] h;
  assign w = {f(a,b[0]), b};
  always @(posedge clk) begin y <= g(q,b[0]) >> b[1:0]; if (b[2]) z <= f(a,1'b1) / 3; k(a, b[1], h); q <= h >> 1; end
endmodule
