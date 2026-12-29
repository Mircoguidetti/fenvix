module ai175(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [23:0] o0, output logic [23:0] o1, output logic [19:0] o2, output logic [12:0] o3, output logic [11:0] o4, output logic [12:0] o5, output logic [11:0] o6, output logic [12:0] o7);
 logic signed [23:0] s0;
 logic signed [23:0] s1;
 logic [19:0] s2;
 logic [12:0] s3;
 logic signed [11:0] s4;
 logic l4; wire g4;
 logic [12:0] s5;
 logic signed [11:0] s6;
 logic l6; wire g6;
 logic [12:0] s7;
 always_comb begin s0 = 0; for (int k=0;k<2;k++) begin if (1) s0 -= $signed(a[k*12 +: 12]) * (a[k*12 +: 12]); end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if ((((s0[6:1] | 15'(w)) == ({i, i} != ($signed(j) << j) ? (w == a ? $signed(j) : a) : s0) ? -((i + v)) : ((v - a) > (v * j) ? (a[13:12] != s0 ? i : i) : (w >> 12))) > w ? ((15'(v) * (i >> 2)) < (w + ($signed(s0) != $signed(b) ? v : i)) ? {3{$unsigned(c)}} : 15'((w | b))) : (&(12'(s0[19:13])) <<< j))) s1 <= {$signed(s0), $signed(j)}; else s1 <= s1 - ((&((s0 <= (v - a) ? (i * w) : 32'sd5)) - (8'sd5 & ((w >>> j) + b))));
 assign s2 = c;
 always_ff @(posedge clk) case (i[1:0]) 0: s3 <= ((^((a ^ w)) * -(15'(b))) > (4'd5 + s1[7:5]) ? b : (((j << 12) << j) <<< 2)); 1: s3 <= ((((i >= s0 ? $unsigned(s0) : s1) - 24'(s2)) & ((i >>> i) - (s1 + w))) >>> 12);  endcase
 always_latch if (!clk) l4 = v; assign g4 = clk & l4; always_ff @(posedge g4) s4 <= s0;
 always_ff @(posedge clk) begin s5 <= ((32'd1 | (15'(v) - -(s3[11:9]))) + (12'(j[1:0]) + (($signed(s3) & v) - ($signed(a) != i ? $signed(s3) : $unsigned(a))))); if (15'(~((32'sd0 | j)))) s5 <= $unsigned(s0); end
 always_latch if (!clk) l6 = s4; assign g6 = clk & l6; always_ff @(posedge g6) s6 <= 16'sd7;
 assign s7 = (({s0, s2[16:3]} > (&(w) > 16'd2 ? {2{s0}} : s4) ? ($unsigned(s2) < (s5 != v ? s2[14:11] : a) ? $signed(s2) : (s0 * s6[10:9])) : ((s4 * s0) | s6[2:0])) - ((4'd5 + s2) * s5));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
