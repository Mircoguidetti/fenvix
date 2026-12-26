`define BODY always_comb case (s) inside [-4:3]: o = 1; default: o = 0; endcase assign e = s >= -4 && s <= 3;
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
