module ai188(input logic clk, rst_n, input logic [13:0] a, input logic signed [13:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [13:0] o0, output logic [0:0] o1, output logic [19:0] o2, output logic [13:0] o3);
 logic [13:0] s0;
 logic signed [0:0] s1;
 logic [19:0] s2;
 logic signed [13:0] s3;
 assign s0 = ((14'(4'sd0) * (($signed(c) + b) != &($unsigned(a)) ? {b[(i%2)*7 +: 7], c[2:2]} : ($signed(j) | i))) >> j);
 assign s1 = ((a[(i%2)*7 +: 7] - (w << j)) < {2{b[(i%2)*7 +: 7]}} ? ((($signed(s0) & $signed(s0)) < s0 ? (w << i) : i) < b ? (&(j) ^ 7'(i)) : {b, $signed(a)}) : (((s0 != $signed(c) ? c : w) <= 10'(s0[11:4]) ? $unsigned(j) : (b | $signed(j))) | 32'sd2));
 assign s2 = c;
 assign s3 = &(((($unsigned(s0) * i) <= ($signed(s2) | $signed(c)) ? $signed(s0) : (i + j)) | ~((s1 ^ $signed(s0)))));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
