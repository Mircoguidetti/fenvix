module t_c1(input clk, input signed [7:0] a, b, output logic [1:0] z, ok); always_comb case (a - b) inside [-128:-1]: z = 1; [0:9]: z = 2; 8'd10: z = 3; default: z = 0; endcase
 wire signed [7:0] d = a - b; assign ok = d inside {[-128:-1]} ? 1 : d inside {[0:9]} ? 2 : d == 10 ? 3 : 0; endmodule
