package p; localparam K = 7; function automatic [31:0] f(input [31:0] x); return x << 1; endfunction endpackage
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
import p::*; assign o = f(a) + K; assign e = a * 2 + 7;
endmodule
