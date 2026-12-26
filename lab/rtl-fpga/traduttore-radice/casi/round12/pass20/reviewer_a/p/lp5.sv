
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [7:0] A = 200, B = 100; localparam [15:0] Y = A + B; localparam [15:0] Z = (A + B) >> 1; localparam [7:0] W = (A + B) >> 1; assign o = Y + Z + W; assign e = 300 + 150 + 22;
endmodule
