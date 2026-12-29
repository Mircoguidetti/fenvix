module ai160(input logic clk, ck2, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [7:0] o1, output logic [19:0] o2, output logic [7:0] o3, output logic [15:0] o4);
 logic signed [15:0] s0;
 logic l0; wire g0;
 logic signed [7:0] s1;
 logic signed [19:0] s2;
 logic l2; wire g2;
 logic signed [7:0] s3;
 logic signed [15:0] s4;
 always_latch if (!ck2) l0 = b; assign g0 = ck2 & l0; always_ff @(posedge g0) s0 <= (^(({v, a} - (i * $signed(c)))) | 11'(v));
 assign s1 = (({3{j}} != ((i == w ? b[(i%3)*8 +: 8] : w) * 8'sd0) ? ({2{s0}} + $unsigned(b)) : (8'($unsigned(b)) <<< i)) * ((($unsigned(j) * w) << j) <= ((s0[10:3] >= v ? i : j) <= 4'd2 ? a[(i%3)*8 +: 8] : (s0 * w)) ? $signed(s0) : s0));
 always_latch if (!clk) l2 = i; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= ((-((w > b ? c : w)) & 32'sd0) + ({$signed(s0), s0} <<< j));
 always_ff @(posedge ck2) begin s3 <= $unsigned(s1); if ({j, a}) s3[3 +: 4] <= (({b, $signed(s0)} + ((s1[2:2] * s0) <<< j)) & 11'(((v ^ $signed(b)) * j))); s3[6] <= {j, a}; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if ((v - (i >> 2))) s4 <= 8'((8'd1 ^ (8'sd7 <= ($signed(s1) - i) ? (s0 ^ w) : v))); else s4 <= ((j == w ? s0 : s1) > -(11'((s1[6:2] * s2))) ? (((w <<< j) > 4'd1 ? (s2 & v) : ($signed(b) & s2)) < ((s2[7:3] >= v ? s1 : s3[7:5]) >> 8) ? ((i * j) > (s3[7:1] == $signed(s2) ? $signed(s1) : $signed(s1)) ? 4'd4 : ($signed(s0) | s0)) : b[4:4]) : $signed(a));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
