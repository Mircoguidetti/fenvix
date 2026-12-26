
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [1:0][2:0][3:0] m; assign m = w; always_comb begin o = 0; foreach (m[i,,k]) o += m[i][0][k] << k; end assign e = w[3:0] + w[15:12];
endmodule
