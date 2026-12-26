
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam N = 3; for (genvar i = 0; i < N; i++) for (genvar j = 0; j <= i; j++) begin : g assign o[i*4 + j] = a[i] ^ b[j]; end assign o[31:11] = 0; assign o[3:1] = 0; assign o[7:6] = 0; assign e = {a[2] ^ b[2], a[2] ^ b[1], a[2] ^ b[0], 2'b0, a[1] ^ b[1], a[1] ^ b[0], 3'b0, a[0] ^ b[0]};
endmodule
