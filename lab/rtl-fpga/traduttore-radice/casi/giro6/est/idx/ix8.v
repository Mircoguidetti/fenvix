module ix8(input clk, input [31:0] x, input [5:0] i6, output reg [7:0] r);
  wire [3:0][7:0] p = x;
  always @(posedge clk) r <= p[i6];
endmodule
