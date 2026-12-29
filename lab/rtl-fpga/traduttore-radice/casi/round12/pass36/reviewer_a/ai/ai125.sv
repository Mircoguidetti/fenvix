module ai125(input logic clk, rst_n, input logic [17:0] a, input logic signed [17:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [9:0] o0, output logic [15:0] o1, output logic [17:0] o2, output logic [31:0] o3, output logic [8:0] o4, output logic [7:0] o5);
 logic [9:0] s0;
 logic signed [15:0] s1;
 logic signed [17:0] s2;
 logic [31:0] s3;
 logic [31:0] m3 [6];
 logic signed [8:0] s4;
 logic l4; wire g4;
 logic [7:0] s5;
 logic [7:0] m5 [4];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if ((((b[15:11] <<< j) + ((v & v) - (v ^ a))) > ({i, i} | b[16:10]) ? b[17:6] : {a, j})) s0 <= b[2:0]; else s0 <= s0 - ((j[1:1] <= 32'sd7 ? 9'(32'sd2) : ~(w)));
 always_ff @(posedge clk) begin s1 <= ((((i << 2) & {2{s0}}) - ((v + s0) < ^(w) ? (b * a[17:10]) : $unsigned(s0))) < j ? s0 : s0); if (((4'd3 * s0) * {2{c[4:1]}})) s1[3 +: 8] <= (((i - &(i)) - (s0 ^ a)) > ^(a) ? 4'd1 : w); s1[6] <= ((4'd3 * s0) * {2{c[4:1]}}); end
 always_comb begin s2 = 0; for (int k=0;k<2;k++) begin if (1) s2 -= $signed(a[k*9 +: 9]) * $signed(a[k*9 +: 9]) + k; end end
 always_ff @(posedge clk) if (w) if (32'(a[2:0]) < 6) begin m3[a[2:0]] <= ((s1 + ((s2 != $signed(s1) ? s2[12:10] : s3) >> i)) + (i >>> j)); end
 always_ff @(posedge clk) if (v) s3 <= m3[b[2:0]];
 always_latch if (!clk) l4 = v; assign g4 = clk & l4; always_ff @(posedge g4) s4 <= ((((s1 * s0) * s1) * |($unsigned(c))) != s0 ? (|(s2) >>> i) : ((s1[8:5] >>> 9) <= $unsigned(b) ? $unsigned(s0) : 32'd4));
 always_ff @(posedge clk) if (w)  begin m5[a[1:0]] <= ((((s2 <<< 9) != 32'sd4 ? {s0, i} : (s5 - s3)) * $unsigned(c)) & (((s2 - $unsigned(j)) + 32'sd3) * ($signed(j) ^ (b == s2 ? s5 : $signed(j))))); end
 always_ff @(posedge clk) if (v) s5 <= m5[2'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
