
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam signed [3:0] A = 4'sd7; localparam int Y = A + 4'sd1; localparam Z = A + 4'sd1; assign o = Y + Z; assign e = 0;
endmodule
