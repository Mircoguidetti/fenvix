module ai151(input logic clk, rst_n, input logic [47:0] a, input logic signed [47:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [11:0] o1, output logic [12:0] o2, output logic [15:0] o3, output logic [23:0] o4);
 logic [15:0] s0;
 logic [11:0] s1;
 logic [12:0] s2;
 logic l2; wire g2;
 logic [15:0] s3;
 logic signed [23:0] s4;
 always_ff @(posedge clk) begin s0 <= 16'sd7; if (((((w + w) & (w == a ? i : w)) * i) != (((b == c[9:9] ? j : c) <= c ? (v * c) : w) | (j[1:0] + (a[(i%4)*12 +: 12] == $unsigned(a) ? v : b[47:14]))) ? v : ({j, b} << i))) s0 <= ($signed(a) | ((($signed(c) * i) * (v * j[1:0])) >>> 2)); end
 assign s1 = i;
 always_latch if (!clk) l2 = w; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= (16'd3 + 15'(i));
 assign s3 = (15'(((c * j) | j)) - ((4'sd3 <<< 2) ^ (($signed(s0) >= $signed(s2) ? s2 : b) * i)));
 always_comb begin s4 = 0; for (int k=0;k<4;k++) begin if (1) s4 += $signed(a[k*12 +: 12]) * $unsigned(a[k*12 +: 12]) >>> i; end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
