
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam int A = -5; localparam [7:0] Y = A >> 1; localparam [7:0] Z = A / 2; localparam int M = A % 3; assign o = {Y, Z, 8'(M)}; assign e = {8'hfd, 8'hfe, 8'hfe};
endmodule
