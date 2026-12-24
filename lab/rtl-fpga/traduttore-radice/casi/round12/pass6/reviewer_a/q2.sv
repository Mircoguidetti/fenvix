module t(input clk, input [1:0] we, input d, input [3:0] i, input [3:0] r, output [1:0] v);
 logic [15:0] valid [2]; for (genvar w=0; w<2; w++) begin always_ff @(posedge clk) if (we[w]) valid[w][i] <= d; assign v[w] = valid[w][r]; end
endmodule
