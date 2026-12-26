
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [2:0] K = 7; logic [(K + 3'd2):0] x; assign o = $bits(x); assign e = 2;
endmodule
