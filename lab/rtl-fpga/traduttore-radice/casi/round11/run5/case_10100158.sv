
module case_10100158(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [7:0] p, output logic [5:0] o_v1 [0:3]);
  reg [5:0] v1 [0:3], v1_d [0:3]; always_comb begin v1_d = v1; if (d[0]) v1_d[d[1:0]] = v1_d[d[1:0]] + 1; if (sel) v1_d[e[1:0]] = e; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v1 <= '{default: 0}; else v1 <= v1_d; assign o_v1 = v1;
  wire h2, h3;
  assign h2 = (~sel) & h3;
  assign h3 = en | h2;
  reg [5:0] q4 = 6'd63;
  always @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 6'h2a; else q4 <= (h3 ? v1[1] : d);
  reg [5:0] q5;
  always @(posedge clk) q5 <= (h2 ? q4 : q4);
  reg [5:0] t6; always @(posedge clk) t6 = (d & 6'h2a);
  wire b7 = h3;
  wire [3:0] k8;
  assign k8[3] = en & k8[2];
  assign k8[0] = h3 & (h3 & b7);
  assign k8[1] = (~b7) | k8[0];
  assign k8[2] = b7 | k8[1];
  reg [5:0] q9;
  always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 6'd0; else q9 <= (en ? e : q4);
  wire b10 = (~sel);
  reg [5:0] q11;
  always @(negedge clk) if (q9[5]) q11 <= q11;
  assign o = {v1[1], q4, q5, t6, q9, q11}; assign p = {en, sel, h2, h3, b7, k8[1], k8[3], b10};
endmodule
