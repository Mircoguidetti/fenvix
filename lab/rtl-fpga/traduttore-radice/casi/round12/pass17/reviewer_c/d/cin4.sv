module t(input signed [3:0] s, output logic y); always_comb case (s) inside [4'd8:4'd15]: y = 1; default: y = 0; endcase endmodule
