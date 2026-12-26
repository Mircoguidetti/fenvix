module u #(parameter [31:0] M = "YES")(input [7:0] x, output [31:0] y); generate if (M == "NO") assign y = x + 1; else assign y = x; endgenerate endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.M("NO")) i(a, o); assign e = a + 1;
endmodule
