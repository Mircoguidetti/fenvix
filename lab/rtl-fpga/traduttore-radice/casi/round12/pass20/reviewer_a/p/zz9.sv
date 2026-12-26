
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire signed [7:0] sa = a, sb = b; wire signed [8:0] f = sa + sb; assign o = f > 127 ? 127 : f < -128 ? -128 : f; wire signed [31:0] g = $signed(a) + $signed(b); assign e = g > 127 ? 127 : g < -128 ? 32'hffffff80 : g;
endmodule
