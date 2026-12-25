module t(input [3:0] s, input signed [3:0] a, input signed [7:0] c, output logic [3:0] o);
 always_comb case (s) a: o = 1; c: o = 2; default: o = 3; endcase
endmodule
