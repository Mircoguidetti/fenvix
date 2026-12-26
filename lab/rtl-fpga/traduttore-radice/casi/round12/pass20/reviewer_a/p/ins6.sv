
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam int L[3] = '{1, 2, 3}; int x; assign x = a; assign o = x inside {L}; assign e = a == 1 || a == 2 || a == 3;
endmodule
