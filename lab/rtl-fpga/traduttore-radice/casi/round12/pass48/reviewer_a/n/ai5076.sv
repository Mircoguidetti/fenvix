module t (input logic clk, rst_n, en, v, input logic [31:0] a, b, output logic [11:0] o_s1, output logic [11:0] o_s5, output logic [0:0] o_s8, output logic [1:0] o_s6, output logic [7:0] o_s10);
  logic signed [11:0] s1;
  logic signed [26:0] s2;
  assign s2 = ($signed(a[30:4]) + 8) >>> 4;
  assign s1 = s2 > 2047 ? 12'sd2047 : s2 < -2048 ? -12'sd2048 : s2[11:0];
  logic [11:0] m2 [8];
  logic [8:0] s4;
  assign s4 = a[2 +: 9];
  always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) if (s4[i]) m2[s4[3*i +: 3]] = m2[s4[3*i +: 3]] + b[11:9]; end
  logic [11:0] s5;
  assign s5 = m2[s1[10:8]];
  logic [1:0] s6;
  logic [0:0] m6 [2];
  always_ff @(posedge clk) begin for (int i = 1; i > 0; i--) m6[i] <= m6[i-1]; m6[0] <= b[21 +: 1]; end
  always_ff @(posedge clk) if (en) begin s6 <= {s6[0:0], a[3]}; end
  logic [0:0] s8;
  assign s8 = m6[1];
  logic [7:0] m8 [32]; initial for (int i = 0; i < 32; i++) m8[i] = 0;
  logic [7:0] s10;
  logic [4:0] s11;
  logic [4:0] s12; assign s12 = 5'({s8, s5, s5, a, b});
  assign s11 = s5[1 +: 5];
  logic [0:0] s13;
  assign s13 = a[13 +: 1];
  logic [7:0] s14;
  assign s14 = a[21:14];
  logic [4:0] s15; assign s15 = 5'({s8, s8, b, a, b});
  always_ff @(posedge clk) if (en) begin if (b[0]) begin if (s13[0]) m8[s11] <= s14; end s10 <= m8[s12]; end
  assign o_s1 = s1;
  assign o_s5 = s5;
  assign o_s8 = s8;
  assign o_s6 = s6;
  assign o_s10 = s10;
endmodule
