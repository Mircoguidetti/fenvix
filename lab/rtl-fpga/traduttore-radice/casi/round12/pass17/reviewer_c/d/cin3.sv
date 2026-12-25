module t(input signed [3:0] s, input signed [7:0] b, output logic [1:0] y); always_comb case (s) inside [-3:-1]: y = 1; [8'h00:8'h03]: y = 2; default: y = 0; endcase endmodule
