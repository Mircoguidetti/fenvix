module u #(parameter signed [7:0] P = 0)(output [31:0] y); wire signed [31:0] z = P; assign y = z; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(8'hff) i(o); assign e = 32'hffffffff;
endmodule
