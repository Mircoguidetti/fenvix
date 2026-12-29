module ai141(input logic clk, rst_n, input logic [17:0] a, input logic signed [17:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [17:0] o0, output logic [17:0] o1, output logic [9:0] o2, output logic [2:0] o3, output logic [31:0] o4, output logic [0:0] o5, output logic [17:0] o6);
 logic [17:0] s0;
 logic signed [17:0] s1;
 logic signed [9:0] s2;
 logic signed [2:0] s3;
 logic [31:0] s4;
 logic [31:0] m4 [6];
 logic [0:0] s5;
 logic signed [17:0] s6;
 logic l6; wire g6;
 assign s0 = (c[5:0] <<< j);
 always_comb begin s1 = 0; for (int k=0;k<2;k++) begin if (1) s1 += $signed(b[k*9 +: 9]) * $signed(b[k*9 +: 9]) + k; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= '0; else if (i) s2 <= ((((s0 * i) + ($unsigned(s1) <<< i)) - a) * {$unsigned(s0), w}); else s2 <= s2 - ((((32'sd5 ^ j[4:2]) >>> 2) | (((b <<< j) ^ ($unsigned(c) + $signed(s0))) * ((v * $signed(j)) * (s1 | $signed(s1))))));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if ({3{s1}}) s3 <= 9'(16'sd2); else s3 <= s3 - (((18'(w) * {i, c}) - 8'sd7));
 always_ff @(posedge clk) if (w) if (32'(3'(j)) < 6) begin for (int k=0;k<4;k++) if (a[k%18]) m4[3'(j)][k*8 +: 8] <= 8'((((8'sd5 <<< j) - ((v ^ {2{w}}) * ($signed(s1) == {a, j} ? (c + s0) : j)))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s4 <= m4[b[2:0]];
 assign s5 = (j + (($signed(s2) < w ? {s3, $signed(s0)} : -(s3)) + (32'sd5 + (s0[17:13] ^ s4))));
 always_latch if (!clk) l6 = w; assign g6 = clk & l6; always_ff @(posedge g6) s6 <= ((s4[27:1] < 12'({2{s0}}) ? ((v ^ s3) * ($signed(s0) * s1[15:11])) : ((s0 - s4) << 2)) == ((a >> 9) & ~((s5 + s0))) ? 18'(($unsigned(s4) >>> 9)) : {s0, s1[14:9]});
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
