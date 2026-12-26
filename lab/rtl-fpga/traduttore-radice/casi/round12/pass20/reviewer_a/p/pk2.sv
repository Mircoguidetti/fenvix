package p; localparam K = 7; function automatic [7:0] f(input [7:0] x); return x + K; endfunction endpackage package q; import p::*; export p::*; localparam K = p::K * 2; endpackage
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = p::f(a) + q::K; assign e = 8'(a + 7) + 14;
endmodule
