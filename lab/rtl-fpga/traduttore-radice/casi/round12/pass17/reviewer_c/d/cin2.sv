module t(input signed [3:0] s, input signed [7:0] b, output logic [1:0] y); always_comb case (s) inside b: y = 1; [8'h08:8'h0e]: y = 2; default: y = 0; endcase endmodule
