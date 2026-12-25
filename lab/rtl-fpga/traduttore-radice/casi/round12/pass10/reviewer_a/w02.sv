module w02(input clk, input [31:0] d, input [6:0] p, input [41:0] e, output reg [95:0] v, output reg [31:0] q);
  always_comb begin v = 1; v[p +: 42] = e; end
  always_ff @(posedge clk) q <= d;
endmodule
