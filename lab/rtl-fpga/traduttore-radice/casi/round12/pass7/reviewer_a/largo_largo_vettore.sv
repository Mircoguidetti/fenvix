module t(input clk, input [71:0] d, input s, output [71:0] y);
 logic [71:0] r; assign y = r;
 always_ff @(posedge clk) for (int i=0;i<72;i++) r[i] <= s ? d[i] : r[71-i] ^ d[i];
endmodule
