module t(input signed [3:0] s, input [7:0] b, output logic [3:0] o);
 always_comb case (s) 8'h0f: o = 1; 8'hff: o = 2; default: o = 3; endcase
endmodule
