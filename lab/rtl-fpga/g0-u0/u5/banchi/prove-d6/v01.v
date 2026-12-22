module v01(input clk, input rst_b, input d, output reg q);
  always @(posedge clk or negedge rst_b) if (!rst_b) q <= 0; else q <= d;
endmodule
