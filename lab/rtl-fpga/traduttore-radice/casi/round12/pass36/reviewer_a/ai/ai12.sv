module ai12(input logic clk, rst_n, input logic [63:0] a, input logic signed [63:0] b, input logic signed [15:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [63:0] o0, output logic [31:0] o1, output logic [0:0] o2, output logic [16:0] o3, output logic [64:0] o4, output logic [15:0] o5);
 logic [63:0] s0;
 logic signed [31:0] s1;
 logic signed [0:0] s2;
 logic [16:0] s3;
 logic signed [64:0] s4;
 logic signed [15:0] s5;
 logic l5; wire g5;
 assign s0 = c;
 always_comb begin s1 = 0; for (int k=0;k<4;k++) begin if (v) s1 ^= $signed(a[k*16 +: 16]) * $signed(a[k*16 +: 16]) >>> i; end end
 always_ff @(posedge clk) begin s2 <= ($signed(s0) - ({s1, b} + {s1, $unsigned(b)})); if (w) s2 <= ((({3{s0[45:44]}} >> i) + ((s0 >>> i) & {3{v}})) + (i << j)); end
 always_ff @(posedge clk) begin s3 <= (s1 < (j >>> 16) ? (((s0 * s1) & (s2 <= s2 ? a : $unsigned(b))) * (v | (s1 <<< 2))) : 32'sd7); if (19'((((s1 != a ? w : $unsigned(s0)) * ($signed(j) + $unsigned(b))) >> 2))) s3 <= 4'd5; end
 assign s4 = (a[(i%4)*16 +: 16] >>> 16);
 always_latch if (!clk) l5 = s0; assign g5 = clk & l5; always_ff @(posedge g5) s5 <= (($unsigned(s1) != ((w + c) << i) ? ($signed(c) << j) : ((s4 >> 16) == (s3 ^ s0) ? (w | j) : (s2 >> 16))) >= (s0 != (($unsigned(b) * s2) != $signed(s3) ? (s3 >> 2) : (s4 | s3)) ? 4'd6 : ((s0 <<< j) * (i == $unsigned(s4) ? $signed(j) : w))) ? &((v & (w <= a[29:6] ? w : $signed(j)))) : ((($signed(s0) * s1) >> 16) ^ ({3{$unsigned(s0)}} << i)));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
