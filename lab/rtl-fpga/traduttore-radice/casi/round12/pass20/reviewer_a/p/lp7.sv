
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [3:0] A = 12; localparam int N = A * 2; logic [N-1:0] x; assign x = '1; assign o = x; assign e = 32'hffffff;
endmodule
