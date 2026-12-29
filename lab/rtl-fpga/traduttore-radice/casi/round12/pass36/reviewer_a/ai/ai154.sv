module ai154(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [15:0] o1, output logic [2:0] o2, output logic [7:0] o3, output logic [7:0] o4);
 logic [7:0] s0;
 logic signed [15:0] s1;
 logic signed [2:0] s2;
 logic l2; wire g2;
 logic [7:0] s3;
 logic [7:0] s4;
 always_ff @(posedge clk) begin s0 <= i; if (v) s0[1 +: 4] <= (11'((w * {a[(i%3)*8 +: 8], v})) - ((16'sd0 ^ (v <<< j)) + |((a[17:17] >= j ? a[11:0] : v)))); s0[0] <= v; end
 assign s1 = (16'((4'd4 - j)) <= (8'sd3 * s0) ? {3{s0}} : w);
 always_latch if (!clk) l2 = i; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= 16'(16'(((v & s0) >>> j)));
 assign s3 = {b[4:4], $unsigned(s1)};
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (j) s4 <= ((16'd1 * ((j - w) + ($unsigned(s1) + c))) ^ {3{w}}); else s4 <= s4 - (((8'((s3 == s3[1:1] ? $unsigned(a) : s3)) != b ? s1 : {s3, $signed(s1)}) * {i, a[(i%3)*8 +: 8]}));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
