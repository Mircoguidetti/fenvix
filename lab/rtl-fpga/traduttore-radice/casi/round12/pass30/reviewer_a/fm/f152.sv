module f152(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function automatic [69:0] f(input [69:0] x, input e); integer i; if (e) begin {f[69:26], f[25:0]} = x + 70'd1; end else f = x; endfunction
  function automatic [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin for (i = 0; i < 70; i = i + 1) t[i] = ^(x >> i); g = f(t, e); end endfunction
  task automatic k(input [69:0] x, input e, output [69:0] o); integer i; if (e) begin {o[69:32], o[31:0]} = x + 70'd3; end else o = x; endtask
  reg [69:0] h;
  assign w = &g(a,1'b1);
  always @(posedge clk) begin y <= g(a,b[0]) % 7; z <= g(q,b[0]); k(f(a ^ q,b[1]), b[1], h); q <= h >> 1; end
endmodule
