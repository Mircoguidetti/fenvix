module ai132(input logic clk, rst_n, input logic [11:0] a, input logic signed [11:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [3:0] o0, output logic [3:0] o1, output logic [15:0] o2, output logic [19:0] o3, output logic [15:0] o4);
 logic [3:0] s0;
 logic l0; wire g0;
 logic [3:0] s1;
 logic l1; wire g1;
 logic signed [15:0] s2;
 logic [19:0] s3;
 logic signed [15:0] s4;
 always_latch if (!clk) l0 = $signed(s0); assign g0 = clk & l0; always_ff @(posedge g0) s0 <= ({w, a} - 32'sd6);
 always_latch if (!clk) l1 = s0; assign g1 = clk & l1; always_ff @(posedge g1) s1 <= ((((w << j) != (v != c ? j : a[(i%3)*4 +: 4]) ? 4'(s0) : $signed(a)) ^ (v - {3{c}})) >> j);
 always_comb begin s2 = 0; for (int k=0;k<3;k++) begin if (1) s2 ^= $signed(a[k*4 +: 4]) * (b[k*4 +: 4]) + k; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if (8'sd0) s3 <= (4'sd0 & s0); else s3 <= ~(!(({3{$unsigned(b)}} * $unsigned(c))));
 always_comb begin s4 = 0; for (int k=0;k<3;k++) begin if (v) s4 -= $signed(a[k*4 +: 4]) * (b[k*4 +: 4]) + k; end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
