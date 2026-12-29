module ai146(input logic clk, ck2, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [6:0] o0, output logic [13:0] o1, output logic [19:0] o2, output logic [31:0] o3);
 logic [6:0] s0;
 logic signed [13:0] s1;
 logic [19:0] s2;
 logic l2; wire g2;
 logic [31:0] s3;
 logic [31:0] m3 [16];
 assign s0 = 4'd0;
 always_ff @(posedge clk) case (i[1:0]) 0: s1 <= ((({3{$signed(b)}} + 14'(w)) != ((i + v) - ^(c)) ? (c << 7) : {s0, w}) > (($signed(c) | (v - $signed(j))) != ({w, $signed(c)} == {3{$signed(a)}} ? 8'd1 : (s0[4:4] * $signed(s0))) ? ((j - i) * (a[18:0] == s0 ? $unsigned(c) : c)) : {a, a}) ? b : (7'(10'($unsigned(s0))) * {s0, b})); 1: s1 <= (s0 & ((($unsigned(s0) > c ? j : w) * (a <<< j)) + ((i >>> 2) << 2))); default: s1 <= (-($unsigned(a)) - s0[6:3]); endcase
 always_latch if (!clk) l2 = s1; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= ((c + j) <= 7'({3{i}}) ? ($unsigned(j) * w) : ((s0[4:2] * (b - s1)) + ((b[10:10] & $signed(s0)) * {2{$unsigned(s1)}})));
 always_ff @(posedge clk) if (w)  begin m3[4'(j)] <= {a, s2[19:12]}; end
 always_ff @(posedge clk) if (v) s3 <= m3[4'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
