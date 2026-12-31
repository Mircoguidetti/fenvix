module t (input logic clk, rst_n, en, v, input logic [31:0] a, b, output logic [11:0] o_s3, output logic [23:0] o_s5, output logic [15:0] o_s6, output logic [11:0] o_s9);
  logic [11:0] m0 [8];
  logic [8:0] s2;
  assign s2 = b[9:1];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < 8; i++) m0[i] = 0; end else begin for (int i = 0; i < 3; i++) if (s2[i]) m0[s2[3*i +: 3]] = m0[s2[3*i +: 3]] + 1; end
  logic [11:0] s3;
  assign s3 = m0[a[3 +: 3]];
  logic [23:0] s4; assign s4 = 24'({s3, b, s3, a, b});
  logic [23:0] s5;
  assign s5 = (s4 >> b[5 +: 5]) | (s4 << (24 - b[5 +: 5]));
  logic [15:0] s6;
  logic [15:0] s7;
  logic [15:0] s8;
  assign s7 = b[4 +: 16], s8 = b[28:13];
  for (genvar i = 0; i < 2; i++) begin  always_ff @(posedge clk , negedge rst_n) if (!rst_n) begin s6[i*8 +: 8] <= '0; end else begin s6[i*8 +: 8] <= {s7[i*8 + 4 +: 4], s8[i*8 +: 4]}; end end
  logic signed [11:0] s9;
  logic signed [7:0] u9 [3]; assign u9[0] = b[7 +: 8]; assign u9[1] = s3[9:2]; assign u9[2] = s6[4 +: 8];
  always_ff @(posedge clk) begin automatic logic signed [7:0] m = u9[0]; for (int i = 1; i < 3; i++) if (u9[i] > m) m = u9[i]; s9 <= m; end
  assign o_s3 = s3;
  assign o_s5 = s5;
  assign o_s6 = s6;
  assign o_s9 = s9;
endmodule
