`define Q(x) `"x`"
`ifndef NAME
`define NAME `Q(A)
`endif
module t10(input wire clk, input wire [7:0] d, output reg [47:0] q);
  initial q = 0;
  always @(posedge clk) q <= {d,`NAME};
endmodule
