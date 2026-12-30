module rot #(parameter C = 16)(input clk, en, input [C*19-1:0] d, output logic [C*19-1:0] q);
 typedef logic [C-1:0][18:0] row_t; row_t t; always_ff @(posedge clk) if (en) t <= {t[C-2:0], t[C-1]}; else t <= d; assign q = t; endmodule
module rot2 #(parameter C = 16)(input clk, en, input [1:0] c, input [C*19-1:0] d, output logic [C*19-1:0] q);
 typedef logic [C-1:0][18:0] row_t; row_t [1:0] t, n; always_comb begin n = t; if (c[0]) foreach (n[i]) n[i] = {n[i][C-2:0], n[i][C-1]}; else if (c[1]) n[1] = d; else n[0] = n[1]; end always_ff @(posedge clk) t <= n; assign q = t[0]; endmodule
