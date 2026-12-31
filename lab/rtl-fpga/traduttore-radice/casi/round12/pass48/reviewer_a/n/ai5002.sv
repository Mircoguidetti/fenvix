module t (input logic clk, rst_n, en, v, input logic [31:0] a, b, output logic [0:0] o_s3, output logic [2:0] o_s1, output logic [3:0] o_s5, output logic [1:0] o_s4, output logic [15:0] o_s9, output logic [31:0] o_s12, output logic [15:0] o_s21);
  logic [2:0] s1;
  logic [0:0] m1 [3];
  always_ff @(posedge clk) if (v) begin m1[0] <= a[10 +: 1]; for (int i = 1; i < 3; i++) m1[i] <= m1[i-1]; end
  always_ff @(posedge clk) begin s1 <= {s1[1:0], en}; end
  logic [0:0] s3;
  assign s3 = m1[2];
  logic [1:0] s4;
  logic [3:0] s5;
  localparam logic [1:0] E5_A = 0, E5_B = 1, E5_C = 2, E5_D = 3;
  logic [2:0] s6; assign s6 = 3'({s3, a, a, a, b});
  logic [3:0] s7; assign s7 = 4'({s1, b, s3, a, b});
  logic [4:0] s8; assign s8 = 5'({s3, a, s3, a, b});
  always_ff @(posedge clk) begin s5 <= s5 + 1; priority case (s4) E5_A: if (a[3]) begin s4 <= E5_B; s5 <= 0; end E5_B: if (s5 == 5) s4 <= ^b[13:9] ? E5_C : E5_D; E5_C: begin s4 <= E5_D; if (|b[8:6]) s4 <= E5_A; end default: s4 <= E5_A; endcase end
  logic [15:0] s9;
  logic [3:0] s10; assign s10 = 4'({s4, b, s5, a, b});
  always_comb case (s10) 0: s9 = 43692; 1: s9 = 32828; 2: s9 = 17805; 3: s9 = 13593; 4: s9 = 41846; 5: s9 = 20844; 6: s9 = 25841; 7: s9 = 60761; 8: s9 = 3523; default: s9 = 0; endcase
  logic [31:0] m10 [32]; initial for (int i = 0; i < 32; i++) m10[i] = 0;
  logic [31:0] s12;
  logic [4:0] s13;
  logic [4:0] s14; assign s14 = 5'({s3, s9, a, a, b});
  logic [4:0] s15; assign s15 = 5'({s5, s3, s4, a, b});
  assign s13 = s15;
  logic [3:0] s16;
  assign s16 = b[29:26];
  logic [31:0] s17;
  logic [31:0] s18; assign s18 = 32'({s1, s1, s5, a, b});
  assign s17 = s18;
  logic [2:0] s19; assign s19 = 3'({s3, s3, s5, a, b});
  always_ff @(posedge clk) if (en) begin if (en) begin if (s16[0]) m10[s13] <= s17; end else s12 <= m10[s13]; end
  logic [15:0] s20; assign s20 = 16'({s3, b, s3, a, b});
  logic [15:0] s21;
  logic [4:0] s22; assign s22 = 5'({s5, a, a, a, b});
  assign s21 = s20 << s22;
  assign o_s3 = s3;
  assign o_s1 = s1;
  assign o_s5 = s5;
  assign o_s4 = s4;
  assign o_s9 = s9;
  assign o_s12 = s12;
  assign o_s21 = s21;
endmodule
