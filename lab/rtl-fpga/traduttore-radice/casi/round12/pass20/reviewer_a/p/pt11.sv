module u #(parameter P = 0)(output [31:0] y); wire [3:0] z = ~P; assign y = z; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.P(4'd12)) i(o); assign e = 32'd3;
endmodule
