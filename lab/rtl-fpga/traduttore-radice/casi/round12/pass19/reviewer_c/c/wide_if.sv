module t(input clk, input [7:0] d, output reg [7:0] q);
  wire [69:0] init = 70'h3f_ffffffff_ffffffff;
  always_ff @(posedge clk) if (init[71:64] == 8'h3f) q <= d; else q <= ~d;
endmodule
