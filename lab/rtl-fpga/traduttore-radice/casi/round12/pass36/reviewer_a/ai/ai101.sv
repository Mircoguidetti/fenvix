module ai101(input logic clk, rst_n, input logic [17:0] a, input logic signed [17:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [17:0] o0, output logic [17:0] o1, output logic [8:0] o2, output logic [15:0] o3, output logic [7:0] o4, output logic [31:0] o5);
 logic [17:0] s0;
 logic signed [17:0] s1;
 logic signed [8:0] s2;
 logic [15:0] s3;
 logic [7:0] s4;
 logic [7:0] m4 [6];
 logic [31:0] s5;
 logic [31:0] m5 [6];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if ((8'd5 - w)) s0 <= ($unsigned(b) <<< j); else s0 <= s0 - (((8'sd7 * ((v + i) & w)) ^ (^((a != w ? $signed(c) : c)) >> i)));
 always_comb begin s1 = 0; for (int k=0;k<2;k++) begin if (1) s1 += $signed(a[k*9 +: 9]) * $signed(b[k*9 +: 9]) + k; end end
 always_ff @(posedge clk) begin s2 <= 18'({b[15:14], s1}); if (((((w | i) ^ (s1 == a[(i%2)*9 +: 9] ? $unsigned(s0) : w)) | ({3{s1}} != &($unsigned(b)) ? (b != b ? i : i) : ($signed(s0) >> 9))) * i)) s2 <= ((^({2{$unsigned(b)}}) <= (s1[14:11] + $signed(s1)) ? c : b) <= 16'sd0 ? w : (({i, s0[15:10]} + 18'(v)) + ((i < b ? s1 : v) >> j))); end
 assign s3 = 12'(12'((9'(a) >>> 2)));
 always_ff @(posedge clk) if (w) if (32'(3'(j)) < 6) begin m4[3'(j)] <= 8'sd6; end
 always_ff @(posedge clk) if (v) s4 <= m4[3'(i)];
 always_ff @(posedge clk) if (w) if (32'(3'(j)) < 6) begin for (int k=0;k<4;k++) if (a[k%18]) m5[3'(j)][k*8 +: 8] <= 8'(((^(32'sd2) - (18'((w < s3 ? s5 : $signed(s4))) - ({2{s1[7:2]}} + ($signed(b) + b))))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s5 <= m5[3'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
