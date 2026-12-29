module ai171(input logic clk, rst_n, input logic [31:0] a, input logic signed [31:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [31:0] o1, output logic [19:0] o2, output logic [8:0] o3, output logic [2:0] o4, output logic [15:0] o5, output logic [7:0] o6);
 logic [7:0] s0;
 logic [31:0] s1;
 logic [31:0] m1 [8];
 logic signed [19:0] s2;
 logic signed [8:0] s3;
 logic signed [2:0] s4;
 logic signed [15:0] s5;
 logic signed [7:0] s6;
 assign s0 = (11'(c) * w);
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<4;k++) if (a[k%32]) m1[3'(j)][k*8 +: 8] <= 8'((s1[25:20]) >> (8*k)); end
 always_ff @(posedge clk) if (v) s1 <= m1[3'(i)];
 always_ff @(posedge clk) begin s2 <= s0; if ((((i ^ &(i)) * ({w, v} <<< j)) * ((32'sd0 + {s1[15:1], $unsigned(a)}) & (4'd3 - $signed(s0))))) s2 <= $unsigned(s0); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if ($unsigned(s0)) s3 <= ((b[(i%4)*8 +: 8] ^ {$signed(s2), s0[3:3]}) * {s2, a[(i%4)*8 +: 8]}); else s3 <= ((11'($unsigned(s2)) - (s2 + s2)) - !(32'd2));
 always_ff @(posedge clk) begin s4 <= v; if (((32'd6 > (($signed(j) - j) - (s0 - s1)) ? &(-($unsigned(s1))) : {$signed(s2), a}) > (i - ((w <<< i) - b)) ? 4'sd2 : s2[12:9])) s4 <= c; end
 always_comb begin s5 = 0; for (int k=0;k<4;k++) begin if (v) s5 ^= $signed(b[k*8 +: 8]) * $unsigned(b[k*8 +: 8]); end end
 assign s6 = ((8'd0 <= ((s5 ^ s3) < s1 ? (s4 | w) : s4) ? ((v & i) == !(s1) ? ($signed(s2) == s3 ? s4 : b) : (s1 * j)) : (v * (c[7:2] | $signed(c)))) * {s5[13:13], a});
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
