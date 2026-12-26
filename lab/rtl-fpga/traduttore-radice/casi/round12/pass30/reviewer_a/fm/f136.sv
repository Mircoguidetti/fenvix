module f136(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function automatic [69:0] f(input [69:0] x, input e); integer i; begin {f[69:64], f[63:0]} = x + 70'd3; end endfunction
  function automatic [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin begin t[69:22] = x[47:0]; t[21:0] = ~x[21:0]; end if (e) begin {t[69:6], t[5:0]} = x + 70'd2; end end g = t; end endfunction
  task automatic k(input [69:0] x, input e, output [69:0] o); integer i; begin o[69:25] = x[44:0]; o[24:0] = ~x[24:0]; end endtask
  reg [69:0] h;
  assign w = g(a ^ q,b[1]) + 1;
  always @(posedge clk) begin y <= (f(a ^ q,1'b1) > 70'd9); if (b[2]) z <= f(a,1'b1); k(a, b[1], h); q <= h + 1; end
endmodule
