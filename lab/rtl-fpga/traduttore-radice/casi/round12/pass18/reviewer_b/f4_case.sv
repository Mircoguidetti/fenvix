module t_f4(input clk, output logic [15:0] y); // bit i: t = i - 8
 always_comb for (int i = 0; i < 16; i++) begin logic signed [3:0] t; t = 4'(i - 8); case (t) inside [-2:2]: y[i] = 1; default: y[i] = 0; endcase end endmodule
