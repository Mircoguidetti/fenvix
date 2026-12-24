module t(input clk, input rst, input [3:0] fill, input [3:0] set, output [3:0] v);
 logic [15:0][3:0] valid; assign v = valid[set];
 for (genvar w=0; w<4; w++) always_ff @(posedge clk) if (rst) for (int s=0;s<16;s++) valid[s][w] <= 1'b0; else if (fill[w]) valid[set][w] <= 1'b1;
endmodule
