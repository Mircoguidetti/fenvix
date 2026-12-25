module t(input [7:0] a, input signed [3:0] s, output logic [1:0] y); always_comb case (a) inside s: y = 1; [8'h20:8'h30]: y = 2; default: y = 0; endcase endmodule
