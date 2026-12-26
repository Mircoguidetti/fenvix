module u #(parameter M = "YES")(input [7:0] x, output [31:0] y); assign y = $bits(M); endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.M("NO")) i(a, o); assign e = 16;
endmodule
