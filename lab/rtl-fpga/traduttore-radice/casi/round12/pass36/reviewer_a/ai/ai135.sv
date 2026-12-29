module ai135(input logic clk, rst_n, input logic [47:0] a, input logic signed [47:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [0:0] o0, output logic [23:0] o1, output logic [11:0] o2, output logic [19:0] o3, output logic [23:0] o4, output logic [23:0] o5, output logic [2:0] o6, output logic [12:0] o7);
 logic [0:0] s0;
 logic [23:0] s1;
 logic signed [11:0] s2;
 logic signed [19:0] s3;
 logic signed [23:0] s4;
 logic signed [23:0] s5;
 logic signed [2:0] s6;
 logic signed [12:0] s7;
 assign s0 = 4'd4;
 assign s1 = (({j[3:1], j} | s0) >>> 2);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= '0; else if (((($signed(j) & (w >= b[30:16] ? s0 : s0)) != ((s0 * s0) * s0) ? {3{s0}} : ($signed(s1) == ($signed(b) & s1) ? (w & s0) : |(w))) | (((i | s1[14:8]) >>> 12) ^ ({3{j}} * (v * c))))) s2 <= (4'sd2 + (s0 | i)); else s2 <= s2 + 1;
 assign s3 = (((16'sd3 & i) ^ ((s1[18:4] * $signed(s2)) != (w * $unsigned(a)) ? (v - w) : (s2 + $signed(s1)))) | (((w | a) - s2) <<< i));
 always_comb begin s4 = 0; for (int k=0;k<4;k++) begin if (v) s4 -= $signed(a[k*12 +: 12]) * $signed(b[k*12 +: 12]) + k; end end
 always_comb begin s5 = 0; for (int k=0;k<4;k++) begin if (v) s5 += $signed(a[k*12 +: 12]) * $signed(b[k*12 +: 12]) + k; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s6 <= '0; else if (((s3 | -(^(b))) & (((i >>> i) | c) * (($unsigned(s4) * j) - (s2[9:2] * s0))))) s6 <= ($signed(s1) != ((($signed(s5) * a[30:17]) + ($unsigned(s2) + s3)) & $signed(s5)) ? ((s4 ^ (w | s1)) + (s0 - s2[4:2])) : s2); else s6 <= s6 - (s1[20:20]);
 assign s7 = (c + 12'(((w + a) - s4)));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
