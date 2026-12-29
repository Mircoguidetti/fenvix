module ai139(input logic clk, ck2, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [17:0] o0, output logic [9:0] o1, output logic [7:0] o2, output logic [2:0] o3, output logic [19:0] o4, output logic [0:0] o5, output logic [7:0] o6, output logic [9:0] o7);
 logic signed [17:0] s0;
 logic signed [9:0] s1;
 logic l1; wire g1;
 logic [7:0] s2;
 logic signed [2:0] s3;
 logic signed [19:0] s4;
 logic [0:0] s5;
 logic l5; wire g5;
 logic [7:0] s6;
 logic [9:0] s7;
 always_comb begin s0 = 0; for (int k=0;k<4;k++) begin if (v) s0 ^= $signed(a[k*9 +: 9]) * $signed(a[k*9 +: 9]) + k; end end
 always_latch if (!clk) l1 = v; assign g1 = clk & l1; always_ff @(posedge g1) s1 <= (8'd3 | (s0 >> 2));
 always_comb begin s2 = '0; for (int k=0;k<8;k++) if ({2{s1}} > k*3) begin s2 = 8'(k); break; end end
 always_ff @(posedge ck2) begin s3 <= s0; if (s0) s3 <= ((((v << j) >>> 2) + 32'sd7) ^ ^((i <<< 2))); end
 always_ff @(posedge clk) begin s4 <= s3; if (((j - |((s2 + s3))) - (((s3 <= s0 ? s3 : $unsigned(s2)) ^ 4'd6) - ($signed(j) <= {3{s3}} ? {2{s2[3:3]}} : s1)))) s4 <= (((($signed(a) > s0 ? w : i) >> 2) | w) != (32'sd3 - (a[32:13] * (b[(i%4)*9 +: 9] + i))) ? s0[9:3] : ({s1, w} * (12'($signed(s2)) > (i & s1) ? 9'(s3) : $unsigned(s1)))); end
 always_latch if (!clk) l5 = s1; assign g5 = clk & l5; always_ff @(posedge g5) s5 <= 12'((s0[9:1] >>> 2));
 always_comb begin s6 = '0; for (int k=0;k<8;k++) if ((((($signed(s0) | s1) <= $unsigned(b) ? s3 : {s5, w}) - ($signed(c) ^ ($signed(j) << 9))) > ((32'd2 | (s0 * s3)) ^ w) ? {3{w}} : (32'd2 * (($signed(s1) <= s3 ? s2 : v) ^ ($unsigned(s0) <= $unsigned(s0) ? s1 : s3)))) > k*3) begin s6 = 8'(k);  end end
 always_ff @(posedge clk) begin s7 <= (c < s3 ? ((s0 + ($signed(s2) ^ a)) <<< i) : 4'sd2); if (v) s7 <= s4[3:0]; end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
