module f110(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function automatic [69:0] f(input [69:0] x, input e); integer i; if (e) begin {f[69:62], f[61:0]} = x + 70'd4; end else f = x; endfunction
  function automatic [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) for (i = 0; i < 70; i = i + 1) t[i] = x[69-i]; end g = t ^ (t >> 1); end endfunction
  task automatic k(input [69:0] x, input e, output [69:0] o); integer i; begin for (i = 0; i < 70; i = i + 1) o[i] = ^(x >> i); if (e) begin o[69:36] = x[33:0]; o[35:0] = ~x[35:0]; end end endtask
  reg [69:0] h;
  assign w = {g(a ^ q,b[1]), b};
  always @(posedge clk) begin y <= -f(a ^ q,b[1]); if (b[2]) z <= (g(~a,b[0]) > 70'd9); k(q, b[1], h); q <= h + 1; end
endmodule
