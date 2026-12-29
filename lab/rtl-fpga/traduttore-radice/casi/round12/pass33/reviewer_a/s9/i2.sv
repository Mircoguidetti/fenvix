module t(input clk, input signed [3:0] a, input signed [5:0] b, output logic [3:0] y); always_comb case (a) b: y = 1; -6'sd1: y = 2; 3'sd5: y = 3; default: y = 0; endcase endmodule
