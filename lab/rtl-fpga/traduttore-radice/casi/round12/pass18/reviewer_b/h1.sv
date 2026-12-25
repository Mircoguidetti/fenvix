module t_ci(input signed [3:0] s, output logic [1:0] y, output bad);
 always_comb case (s) inside [-4'sd8:-4'sd3]: y = 1; [-4'sd2:4'sd2], 4'sd5: y = 2; default: y = 3; endcase
 wire [1:0] g = s[3] && s[2:0] <= 5 ? 1 : (s[3] || s <= 2 || s == 5) ? 2 : 3; assign bad = y != g; endmodule
module t_ci2(input signed [3:0] s, output logic [1:0] y, output bad);
 always_comb case (s) inside [-8:-3]: y = 1; [-2:2], 5: y = 2; default: y = 3; endcase
 wire [1:0] g = s[3] && s[2:0] <= 5 ? 1 : (s[3] || s <= 2 || s == 5) ? 2 : 3; assign bad = y != g; endmodule
