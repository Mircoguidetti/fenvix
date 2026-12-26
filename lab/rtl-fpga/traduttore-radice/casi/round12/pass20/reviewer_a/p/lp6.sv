
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [7:0] A = 200, B = 100; localparam int S = A > B ? A - B : B - A; localparam int R = B - A; assign o = S + R; assign e = 0;
endmodule
