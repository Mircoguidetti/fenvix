module ai148(input logic clk, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [7:0] o1, output logic [2:0] o2, output logic [0:0] o3, output logic [4:0] o4, output logic [0:0] o5, output logic [19:0] o6);
 logic [7:0] s0;
 logic signed [7:0] s1;
 logic signed [2:0] s2;
 logic [0:0] s3;
 logic [4:0] s4;
 logic [0:0] s5;
 logic l5; wire g5;
 logic signed [19:0] s6;
 always_comb begin s0 = '0; for (int k=0;k<8;k++) if (4'sd7 > k*3) begin s0 = 8'(k);  end end
 always_comb begin s1 = '0; for (int k=0;k<8;k++) if (((16'd0 + (($unsigned(a) >> i) | {3{w}})) - (({v, v} + ($unsigned(c) - $signed(s0))) > {3{s0}} ? ((a[15:0] & w) + (s0 + a[(i%4)*4 +: 4])) : (($signed(s0) - j) < $signed(j) ? (c == $unsigned(a) ? j : $unsigned(c)) : {w, s0}))) > k*3) begin s1 = 8'(k);  end end
 assign s2 = (b[11:3] ^ ({i, s1} != {a, $signed(s0)} ? w : ^(j)));
 always_ff @(posedge clk) case (i[1:0]) 0: s3 <= (($unsigned(s0) <= ({s1, c} * i) ? &((a[6:4] * s1)) : (^(w) >= (s2 == s0 ? s1 : $unsigned(s0)) ? s1 : (s0 >> i))) * ((i == (i ^ w) ? {2{a}} : 7'(c[1:0])) == b ? ((c ^ v) * (s0 >> j)) : 7'((s0 * i)))); 1: s3 <= (4'(((a >> 4) >>> j)) >>> 4); default: s3 <= s1; endcase
 assign s4 = i;
 always_latch if (!clk) l5 = w; assign g5 = clk & l5; always_ff @(posedge g5) s5 <= 8'sd0;
 always_ff @(posedge clk) begin s6 <= (((s3 > ($signed(c) < s0 ? s1 : s0[1:1]) ? 8'(s5) : s5) - s3) > ((w - (s5 ^ s2)) + s0) ? (v + (8'(v) <<< 4)) : s1[2:0]); if ((s3 <= (&((s5 ^ s2)) <= (($signed(c) & j) >>> j) ? s5 : (s2 > 32'sd4 ? s2 : s5)) ? (((c[1:0] + s1[6:4]) >> i) - s3) : (($unsigned(s0) != (s3 * $signed(b)) ? (i * s5) : (b[(i%4)*4 +: 4] + b[4:2])) <= (s2 >= (s0[5:5] < s5 ? b : $unsigned(s1)) ? (i | s1) : ($signed(b) * s0)) ? s5 : v))) s6 <= ((((s2 | $signed(a)) + (w >>> 4)) >= ({3{w}} + (b >>> i)) ? 8'd4 : ((s3 - s2) + ($signed(c) + s3))) | s5); end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
