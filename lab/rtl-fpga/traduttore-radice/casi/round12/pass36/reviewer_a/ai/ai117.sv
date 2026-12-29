module ai117(input logic clk, rst_n, input logic [9:0] a, input logic signed [9:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [31:0] o0, output logic [19:0] o1, output logic [9:0] o2, output logic [5:0] o3, output logic [15:0] o4, output logic [2:0] o5, output logic [7:0] o6);
 logic [31:0] s0;
 logic [31:0] m0 [16];
 logic [19:0] s1;
 logic signed [9:0] s2;
 logic l2; wire g2;
 logic signed [5:0] s3;
 logic signed [15:0] s4;
 logic signed [2:0] s5;
 logic [7:0] s6;
 logic [7:0] m6 [16];
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<4;k++) if (a[k%10]) m0[4'(j)][k*8 +: 8] <= 8'((({a, v} * (((w * s0) <<< j) * ((a ^ j) + ($unsigned(c) + $signed(s0)))))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s0 <= m0[b[3:0]];
 assign s1 = {w, a};
 always_latch if (!clk) l2 = v; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= |({3{a}});
 assign s3 = (({v, i} <<< j) - s2[8:5]);
 always_comb begin s4 = 0; for (int k=0;k<2;k++) begin if (1) s4 -= $signed(a[k*5 +: 5]) * $signed(a[k*5 +: 5]) + k; end end
 always_ff @(posedge clk) case (i[1:0]) 0: s5 <= ((4'sd5 != ((s1 ^ s4) > ($signed(j) + v) ? ($signed(s4) & s1) : ($unsigned(c) == s2 ? s3 : s4)) ? ({2{s4}} - (s1 - s2)) : ((s4 + $unsigned(s4)) != ($signed(a) & c[2:0]) ? (b < $signed(s1) ? s4 : s2) : c[3:0])) | 5'(i)); 1: s5 <= (({3{s1}} > (^($signed(s3)) - (s2 < s1 ? $unsigned(s3) : s2)) ? 16'd3 : (($unsigned(a) + $signed(s4)) * ($signed(j) + s3))) - s0);  endcase
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%10]) m6[4'(j)][k*8 +: 8] <= 8'((((&((s3 * $signed(s3))) + 4'sd1) >>> i)) >> (8*k)); end
 always_ff @(posedge clk) if (v) s6 <= m6[4'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
