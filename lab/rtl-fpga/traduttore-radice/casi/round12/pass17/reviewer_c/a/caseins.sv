module t(input signed [3:0] s, output logic [3:0] o);
 always_comb case (s) inside 8'h0f: o = 1; [8'h08:8'h0e]: o = 2; default: o = 3; endcase
endmodule
