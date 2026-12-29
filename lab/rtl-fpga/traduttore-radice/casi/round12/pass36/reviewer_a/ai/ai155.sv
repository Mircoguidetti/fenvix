module ai155(input logic clk, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [19:0] o0, output logic [2:0] o1, output logic [15:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [6:0] o5, output logic [15:0] o6);
 logic [19:0] s0;
 logic [2:0] s1;
 logic signed [15:0] s2;
 logic [7:0] s3;
 logic [7:0] m3 [4];
 logic [7:0] s4;
 logic [6:0] s5;
 logic [15:0] s6;
 logic [15:0] m6 [16];
 always_ff @(posedge clk) begin s0 <= (14'({v, a[17:16]}) * v); if ((((j[0:0] < (j * v) ? ~(i) : v) + 16'sd7) + (10'((i | v)) + (($signed(a) ^ i) + (c <= c ? a : v))))) s0 <= $unsigned(a); end
 always_ff @(negedge clk) case (i[1:0]) 0: s1 <= ({3{s0}} + ((b ^ 32'd6) == s0 ? (16'sd4 & {i, v}) : ~(($unsigned(j) | w)))); 1: s1 <= {2{c}}; default: s1 <= v; endcase
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= '0; else if ((({3{$signed(a)}} - ((w + w) == (c >= $signed(s0) ? c[6:2] : $unsigned(c)) ? (a - s1) : 16'd5)) - 7'(s0[15:7]))) s2 <= {b, $unsigned(j)}; else s2 <= s2 + 1;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%28]) m3[2'(j)][k*8 +: 8] <= 8'((((s2 & ((s2 <<< j) - ($signed(s3) >> 2))) * {a, s3[6:5]})) >> (8*k)); end
 assign s3 = m3[b[1:0]];
 always_ff @(posedge clk) begin s4 <= (16'sd5 * $unsigned(s3)); if (w) s4 <= (c * (((w >= s1 ? s0 : w) < (v >>> 7) ? (b & s3) : {3{s0[11:7]}}) + ((s2 & s0) == w ? (s0 > s1 ? v : $unsigned(b)) : 14'(s1)))); end
 assign s5 = 7'(^(s3));
 always_ff @(posedge clk) if (w)  begin m6[4'(j)] <= ((((i * s3) >> j) ^ (($signed(s4) ^ $unsigned(s3)) | ($signed(s6) >> 2))) - ($unsigned(c) | ({i, i} >> 2))); end
 assign s6 = m6[4'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
