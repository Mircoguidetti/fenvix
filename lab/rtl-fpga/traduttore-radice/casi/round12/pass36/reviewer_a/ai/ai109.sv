module ai109(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [8:0] o1, output logic [2:0] o2, output logic [15:0] o3, output logic [15:0] o4, output logic [8:0] o5, output logic [15:0] o6, output logic [15:0] o7);
 logic signed [7:0] s0;
 logic signed [8:0] s1;
 logic signed [2:0] s2;
 logic signed [15:0] s3;
 logic signed [15:0] s4;
 logic [8:0] s5;
 logic [15:0] s6;
 logic signed [15:0] s7;
 assign s0 = 32'd1;
 assign s1 = {$unsigned(c), $signed(j)};
 assign s2 = ((($unsigned(c) <<< j) >= (a + (j[1:1] >>> 2)) ? ((a[(i%3)*8 +: 8] + $signed(j)) & (s0 + s1)) : (s0[4:4] ^ s0)) <= |((-(c) + (s0 - w))) ? $signed(b) : c);
 assign s3 = &(((c > w ? v : j) + s0));
 always_comb begin s4 = 0; for (int k=0;k<3;k++) begin if (v) s4 ^= $signed(a[k*8 +: 8]) * (a[k*8 +: 8]); end end
 assign s5 = 16'd0;
 assign s6 = ((b ^ ({i, i} << j)) == s1 ? (s3[0:0] != {3{s3}} ? {$unsigned(s3), b} : a) : ($signed(s5) != ((i != b ? $signed(s0) : s2) | $unsigned(s5)) ? (s4 <= (v - s5) ? 11'(s2) : (s0[5:2] * $unsigned(s5))) : {s3[10:9], $signed(s3)}));
 assign s7 = {c, a};
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
