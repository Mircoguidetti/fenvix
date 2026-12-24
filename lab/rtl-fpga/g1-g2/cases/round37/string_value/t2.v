`ifndef TAG
`define TAG "a\",\"b"
`endif
module t2(input wire clk, input wire [7:0] d, output reg [39:0] q);
  initial q = 0;
  always @(posedge clk) q <= {d,`TAG};
endmodule
