`define BODY u #(.P(8'd200 + 8'd100)) i(o); assign e = 300;
module u #(parameter logic [15:0] P = 0)(output [31:0] y); assign y = P; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
