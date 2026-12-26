module t(input clk, input [7:0] d, output reg [7:0] q);
  wire [9:0] init = 10'h2a5;
  always_ff @(posedge clk) if (init[15:8] != 0) q <= d; 
endmodule
