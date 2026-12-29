module ai116(input logic clk, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [8:0] o0, output logic [17:0] o1, output logic [19:0] o2, output logic [17:0] o3, output logic [19:0] o4, output logic [17:0] o5);
 logic signed [8:0] s0;
 logic [17:0] s1;
 logic signed [19:0] s2;
 logic signed [17:0] s3;
 logic signed [19:0] s4;
 logic signed [17:0] s5;
 assign s0 = ((((i + j) - (c * $signed(a))) >= j ? (i + (w + w)) : (($signed(c) != v ? c : w) | (i < a ? c : $signed(b)))) <<< i);
 always_ff @(posedge clk) case (i[1:0]) 0: s1 <= 18'(({3{w}} <= (b | (v | $signed(j))) ? s0 : a)); 1: s1 <= ((-(16'sd5) != (($signed(s0) * w) - ($signed(b) - b)) ? {s0[7:4], w} : ((b[(i%4)*9 +: 9] * s0) & $signed(s0))) - ({3{c}} * 8'sd1));  endcase
 assign s2 = ({3{b[27:3]}} - v);
 always_comb begin s3 = 0; for (int k=0;k<4;k++) begin if (v) s3 += $signed(a[k*9 +: 9]) * (b[k*9 +: 9]); end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (((((s2 >= s2 ? c[3:3] : s3) | (s3 + s1[15:8])) + (($unsigned(s1) * $signed(s0)) ^ (a < j ? $signed(s1) : w))) + {s2[19:14], $unsigned(s3)})) s4 <= 18'((16'sd4 > {s3[2:0], v} ? ({v, s2} != {j, $signed(c)} ? w : (c > s3[14:11] ? b : j)) : 4'sd2)); else s4 <= s4 + 1;
 always_comb begin s5 = 0; for (int k=0;k<4;k++) begin if (v) s5 ^= $signed(a[k*9 +: 9]) * $unsigned(b[k*9 +: 9]) >>> i; end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
