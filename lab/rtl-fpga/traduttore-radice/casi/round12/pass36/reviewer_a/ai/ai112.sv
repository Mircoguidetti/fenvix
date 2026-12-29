module ai112(input logic clk, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [17:0] o1, output logic [7:0] o2, output logic [15:0] o3, output logic [19:0] o4, output logic [0:0] o5, output logic [19:0] o6, output logic [17:0] o7);
 logic signed [15:0] s0;
 logic signed [17:0] s1;
 logic [7:0] s2;
 logic [7:0] m2 [16];
 logic [15:0] s3;
 logic [15:0] m3 [8];
 logic signed [19:0] s4;
 logic signed [0:0] s5;
 logic signed [19:0] s6;
 logic l6; wire g6;
 logic [17:0] s7;
 assign s0 = ((((a & i) >> j) * ((i - b) != (w < c[3:3] ? c[7:3] : c[2:1]) ? c : (i >> i))) ^ (((a[(i%4)*9 +: 9] - j) << i) < ((c <<< 2) * $signed(c)) ? j : 18'((c * b))));
 assign s1 = {3{s0}};
 always_ff @(posedge clk) if (w)  begin m2[a[3:0]] <= ((!(8'd7) - ((c > s0 ? $signed(s2) : i) * (b[26:13] | s0[2:0]))) >> i); end
 always_ff @(posedge clk) if (v) s2 <= m2[b[3:0]];
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%36]) m3[3'(j)][k*8 +: 8] <= 8'((((({$signed(b), s0} - (s0 >>> j)) + (9'($unsigned(s3)) >>> 9)) > (9'((s1 < i ? b : b[(i%4)*9 +: 9])) >> 9) ? b : (32'sd0 * &((w < s2 ? $signed(s0) : a))))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s3 <= m3[b[2:0]];
 always_ff @(posedge clk) begin s4 <= 12'({2{i}}); if (s2) s4[0 +: 10] <= ((((a - s2) & (c & s3)) - 18'(($signed(s3) * $signed(s0)))) >>> 9); s4[12] <= s2; end
 assign s5 = ((|(($signed(s2) * s4[13:13])) >> i) < (s3[14:9] * (s2 - (s2 - s2))) ? {3{c[4:1]}} : (4'sd6 <= $signed(a) ? 18'((w ^ j)) : (32'd4 + (v - $unsigned(s3)))));
 always_latch if (!clk) l6 = s2; assign g6 = clk & l6; always_ff @(posedge g6) s6 <= (({2{s3}} <= ^($unsigned(j)) ? (9'($unsigned(s2)) & 16'd0) : ({2{s2}} >> 9)) * ((w < |(i) ? s1 : s3) ^ (^(s4[13:10]) * (s4[7:0] << 2))));
 assign s7 = 8'sd4;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
