module f114(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function automatic [23:0] f(input [23:0] x, input e); integer i; begin f[0] = ^x; for (i = 1; i < 24; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function automatic [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin if (e) for (i = 0; i < 24; i = i + 1) t[i] = x[i] ^ e; else t = x + 1; g = ~t; end endfunction
  task automatic k(input [23:0] x, input e, output [23:0] o); integer i; begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end endtask
  reg [23:0] h;
  assign w = f(a,b[1]) % 7;
  always @(posedge clk) begin y <= {g(~a,b[1]), b}; if (b[2]) z <= (g(~a,1'b1) == f(q,b[1])); k(q, b[1], h); q <= h + 1; end
endmodule
