module vr(input clk, input rst, input [7:0] d, output reg [15:0] version, output reg err, output reg [7:0] q);
  initial begin version = 16'h0102; err = 1'b0; q = 0; end
  always @(posedge clk) if (rst) q <= 0; else q <= q + d;
endmodule
