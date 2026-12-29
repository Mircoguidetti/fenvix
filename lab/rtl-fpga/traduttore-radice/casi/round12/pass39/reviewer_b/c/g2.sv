module t(input logic clk, arst_n, input logic [7:0] d, output logic [7:0] q);
 logic [2:0] rs; assign rs[0] = 1'b1;
 for (genvar i=0;i<2;i++) always_ff @(posedge clk or negedge arst_n) if (!arst_n) rs[i+1] <= 0; else rs[i+1] <= rs[i];
 wire rst_n = rs[2];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'h5; else q <= q + d;
endmodule
