
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb case (a) '1: o = 1; default: o = 0; endcase assign e = &a;
endmodule
