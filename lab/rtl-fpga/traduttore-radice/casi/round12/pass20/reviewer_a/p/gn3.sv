
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
genvar i; for (i = 1; i < 32; i = i * 2) begin : g assign o[i] = a[$clog2(i)]; end assign o[0] = 0; assign o[3] = 0; assign o[7:5] = 0; assign o[15:9] = 0; assign o[31:17] = 0; assign e = {a[4], 7'b0, a[3], 3'b0, a[2], 1'b0, a[1], a[0], 1'b0};
endmodule
