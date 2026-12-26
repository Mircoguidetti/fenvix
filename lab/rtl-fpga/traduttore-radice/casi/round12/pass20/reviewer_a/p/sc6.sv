
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb case (w[15:0]) "AB": o = 1; "a": o = 2; default: o = 0; endcase assign e = w[15:0] == 16'h4142 ? 1 : w[15:0] == 16'h0061 ? 2 : 0;
endmodule
