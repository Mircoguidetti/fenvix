module u #(parameter D = 4, localparam L = $clog2(D))(input [7:0] x, output [31:0] y); assign y = x[7:L] + L; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(8) i(a, o); assign e = (a >> 3) + 3;
endmodule
