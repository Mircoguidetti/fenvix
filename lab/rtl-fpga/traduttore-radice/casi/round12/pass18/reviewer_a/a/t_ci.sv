module t_ci(input clk, input [3:0] a, b, input signed [3:0] s, output logic [3:0] y, z, w);
  always_comb case (a + b) inside 5'd16: y = 1; 4'd0: y = 2; [5'd17:5'd20]: y = 3; default: y = 0; endcase
  always_comb case (s) inside -1: z = 1; [4'sd2:4'sd5]: z = 2; default: z = 0; endcase
  always_comb case (a) inside [-3:-1]: w = 1; [2:5]: w = 2; default: w = 0; endcase
endmodule
