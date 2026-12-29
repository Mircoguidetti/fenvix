module ai190(input logic clk, ck2, rst_n, input logic [20:0] a, input logic signed [20:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [13:0] o1, output logic [2:0] o2, output logic [6:0] o3, output logic [6:0] o4);
 logic [7:0] s0;
 logic signed [13:0] s1;
 logic [2:0] s2;
 logic [6:0] s3;
 logic [6:0] s4;
 assign s0 = ($signed(a) * j);
 always_ff @(posedge clk) begin s1 <= v; if (((-(8'd1) != {2{a[20:6]}} ? ((v & s0) <= (w << j) ? 32'd6 : (s0 & s0)) : s0) >= w ? {2{j}} : ($signed(a) * i))) s1[5 +: 7] <= (^((4'sd5 & (i <<< 7))) <<< 2); s1[11] <= ((-(8'd1) != {2{a[20:6]}} ? ((v & s0) <= (w << j) ? 32'd6 : (s0 & s0)) : s0) >= w ? {2{j}} : ($signed(a) * i)); end
 always_ff @(negedge clk) case (i[1:0]) 0: s2 <= ({3{s1[13:1]}} | {3{s0}}); 1: s2 <= ($unsigned(s0) | ^(((s0 == $unsigned(s1) ? j : $unsigned(s1)) << j)));  endcase
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if (14'({b, s1})) s3 <= 8'sd6; else s3 <= ((((s2 == w ? s1 : b[(i%3)*7 +: 7]) * ($signed(s0) | j)) * 10'(s0)) | ^(((b * v) - {3{c}})));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (4'sd3) s4 <= ((((s3 << j) - 8'd0) * s1) != ((($signed(j) * i) - ($signed(s1) != $unsigned(s3) ? $signed(s1) : s0)) << 2) ? (({s3, i} <<< 2) >>> i) : (!(c) == ((s1[11:10] <= a[18:15] ? s1 : $unsigned(s3)) - (a < i ? c : b)) ? ((s0 & s2) < (s2 * s0[6:2]) ? 10'(a) : ($unsigned(s0) - w)) : (($unsigned(s3) >>> 2) ^ (s1 * $signed(s1))))); else s4 <= s4 + 1;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
