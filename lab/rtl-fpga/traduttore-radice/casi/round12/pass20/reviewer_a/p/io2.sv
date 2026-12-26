module u(inout [7:0] p); wire [7:0] z = p + 1; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] x; u i(x); assign x = a; assign o = i.z; assign e = 8'(a + 1);
endmodule
