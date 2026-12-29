module ai179(input logic clk, rst_n, input logic [7:0] a, input logic signed [7:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [19:0] o0, output logic [15:0] o1, output logic [2:0] o2, output logic [7:0] o3);
 logic signed [19:0] s0;
 logic signed [15:0] s1;
 logic [2:0] s2;
 logic [7:0] s3;
 assign s0 = ((w | 8'd5) * (|(&(c)) & a[(i%2)*4 +: 4]));
 always_comb begin s1 = 0; for (int k=0;k<2;k++) begin if (1) s1 ^= $signed(a[k*4 +: 4]) * (b[k*4 +: 4]) + k; end end
 assign s2 = {b, $unsigned(a)};
 assign s3 = (!(s1) - (((s2 - s2) * (a * $signed(s1))) & s2));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
