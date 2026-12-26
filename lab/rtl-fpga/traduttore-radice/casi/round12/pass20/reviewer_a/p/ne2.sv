
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:-1] x; assign x = a[3:0]; logic signed [2:0] k; assign k = $signed({1'b0, b[1:0]}) - 3'sd1; assign o = x[k]; assign e = a[b[1:0]];
endmodule
