package p; localparam K = 7, J = 9; endpackage
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam K = 3; import p::*; assign o = K + p::K + J; assign e = 3 + 7 + 9;
endmodule
