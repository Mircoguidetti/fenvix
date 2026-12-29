module ai174(input logic clk, rst_n, input logic [11:0] a, input logic signed [11:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [19:0] o0, output logic [3:0] o1, output logic [15:0] o2, output logic [15:0] o3, output logic [7:0] o4, output logic [15:0] o5, output logic [3:0] o6);
 logic signed [19:0] s0;
 logic signed [3:0] s1;
 logic signed [15:0] s2;
 logic [15:0] s3;
 logic [15:0] m3 [8];
 logic signed [7:0] s4;
 logic signed [15:0] s5;
 logic signed [3:0] s6;
 always_ff @(posedge clk) case (i[1:0]) 0: s0 <= 8'sd5; 1: s0 <= ({2{v}} ^ (((w >>> 2) <<< 4) | c[2:0]));  endcase
 assign s1 = i;
 always_comb begin s2 = 0; for (int k=0;k<3;k++) begin if (v) s2 ^= $signed(a[k*4 +: 4]) * (b[k*4 +: 4]) + k; end end
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%12]) m3[3'(j)][k*8 +: 8] <= 8'((((8'((s2 < w ? s1 : $unsigned(s3))) <= s0 ? ((a[(i%3)*4 +: 4] + i) >= (w >= $signed(c) ? s2 : v) ? ($signed(c) >>> i) : s3) : 4'({2{$unsigned(c)}})) >> j)) >> (8*k)); end
 assign s3 = m3[3'(i)];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (((({s0, v} < 4'(j) ? (s2 * s0) : ($signed(s0) << 2)) - (~(s3) - |(v))) ^ 7'(s1))) s4 <= v; else s4 <= s4 - ({b, $signed(s2)});
 always_comb begin s5 = 0; for (int k=0;k<3;k++) begin if (1) s5 -= $signed(b[k*4 +: 4]) * $signed(b[k*4 +: 4]); end end
 assign s6 = ((((a >= s4[4:0] ? s1 : i) <= (s5 | v) ? (s1 >> j) : 4'sd5) * 4'(4'd3)) * (((s0 * b[10:7]) <<< i) + ((s3 + a[7:0]) >>> 2)));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
