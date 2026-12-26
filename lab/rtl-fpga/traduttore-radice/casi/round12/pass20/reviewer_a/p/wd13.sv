
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire signed [63:0] p = $signed(w) * $signed(w); assign o = p[63:32]; wire signed [63:0] x = $signed(w); wire signed [63:0] r = x * x; assign e = r[63:32];
endmodule
