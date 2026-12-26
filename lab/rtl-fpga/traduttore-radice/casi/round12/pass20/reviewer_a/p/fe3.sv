
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0][7:0] m; assign m = w; always_comb begin o = 0; foreach (m[i, j]) o = {o[30:0], m[i][j]}; end assign e = w;
endmodule
