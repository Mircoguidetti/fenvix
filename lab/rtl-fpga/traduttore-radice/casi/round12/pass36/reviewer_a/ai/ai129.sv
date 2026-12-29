module ai129(input logic clk, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [15:0] o1, output logic [19:0] o2, output logic [13:0] o3);
 logic signed [15:0] s0;
 logic l0; wire g0;
 logic signed [15:0] s1;
 logic [19:0] s2;
 logic [13:0] s3;
 always_latch if (!clk) l0 = $unsigned(c); assign g0 = clk & l0; always_ff @(posedge g0) s0 <= ^((({a[(i%4)*7 +: 7], b} | (b - a)) << i));
 assign s1 = (16'd2 <= (({b[(i%4)*7 +: 7], c} * (v ^ s0)) ^ s0) ? -(c) : {2{s0}});
 assign s2 = 14'((s1 | (32'd4 & (s0 * $signed(s0)))));
 always_ff @(posedge clk) begin s3 <= ((s2[17:3] - 4'sd3) <<< 7); if (14'(a)) s3 <= (((10'(s2) != ($unsigned(j) * $unsigned(s1)) ? s0[13:5] : (v * w)) >>> 7) <<< 7); end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
