module t(input signed [3:0] s, input signed [7:0] a, input [7:0] u, output logic [3:0] o);
 always_comb case (s) a: o = 1; u: o = 2; default: o = 3; endcase
endmodule
