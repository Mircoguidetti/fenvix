module f130(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function [69:0] f(input [69:0] x, input e); integer i; begin begin {f[69:3], f[2:0]} = x + 70'd5; end if (e) begin f[69:44] = x[25:0]; f[43:0] = ~x[43:0]; end end endfunction
  function [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin if (e) begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end else t = x; g = ~t; end endfunction
  task k(input [69:0] x, input e, output [69:0] o); integer i; if (e) begin o[0] = ^x; for (i = 1; i < 70; i = i + 1) o[i] = o[i-1] ^ x[i]; end else o = 0; endtask
  reg [69:0] h;
  assign w = ^f(a ^ q,b[0]);
  always @(posedge clk) begin y <= {g(a,1'b1), b}; z <= &f(q,b[1]); k(a, b[1], h); q <= h; end
endmodule
