
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam A = 4'd12; logic [A*2-1:0] x; assign x = '1; assign o = $bits(x); assign e = 24;
endmodule
