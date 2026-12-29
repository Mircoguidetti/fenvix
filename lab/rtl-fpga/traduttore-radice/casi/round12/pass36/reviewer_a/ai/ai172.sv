module ai172(input logic clk, rst_n, input logic [13:0] a, input logic signed [13:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [19:0] o1, output logic [0:0] o2, output logic [7:0] o3, output logic [15:0] o4, output logic [7:0] o5);
 logic [15:0] s0;
 logic [15:0] m0 [16];
 logic signed [19:0] s1;
 logic [0:0] s2;
 logic l2; wire g2;
 logic signed [7:0] s3;
 logic signed [15:0] s4;
 logic [7:0] s5;
 always_ff @(posedge clk) if (w)  begin m0[a[3:0]] <= ((j[3:0] >>> j) & (16'sd3 + ((w <<< 2) <= w ? !(w) : (w >> 7)))); end
 assign s0 = m0[4'(i)];
 assign s1 = j;
 always_latch if (!clk) l2 = i; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= b;
 always_comb begin s3 = '0; for (int k=0;k<8;k++) if (((s0 * ((s2 >> 7) & {b, s2})) * $signed(b)) > k*3) begin s3 = 8'(k);  end end
 always_comb begin s4 = 0; for (int k=0;k<2;k++) begin if (v) s4 -= $signed(b[k*7 +: 7]) * $signed(b[k*7 +: 7]) + k; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s5 <= '0; else if ({s0, $unsigned(s1)}) s5 <= ((({3{a}} * s1) & (c ^ v)) | ((v > (j * s3) ? (s0 - s4) : 8'sd3) >> i)); else s5 <= (s4[13:8] + (((s2 != s0 ? j : s0) - |(s2)) * (4'sd4 | s0)));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
