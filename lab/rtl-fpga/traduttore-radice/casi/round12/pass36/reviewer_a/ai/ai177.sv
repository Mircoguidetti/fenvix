module ai177(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [8:0] o1, output logic [8:0] o2, output logic [2:0] o3, output logic [2:0] o4, output logic [15:0] o5, output logic [15:0] o6, output logic [19:0] o7);
 logic [15:0] s0;
 logic [8:0] s1;
 logic signed [8:0] s2;
 logic l2; wire g2;
 logic [2:0] s3;
 logic [2:0] s4;
 logic signed [15:0] s5;
 logic [15:0] s6;
 logic [19:0] s7;
 assign s0 = {3{a}};
 assign s1 = b;
 always_latch if (!clk) l2 = w; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= 11'(({w, $unsigned(b)} - (16'sd6 - $unsigned(c))));
 always_ff @(negedge clk) case (i[1:0]) 0: s3 <= (($signed(s1) == ((i * s1[4:3]) - {v, s0}) ? ((a << i) != (b[19:8] + $unsigned(j)) ? 8'd5 : 32'd0) : 32'd7) * (((i + $signed(s1)) & ~(w)) | (8'd0 <= 16'sd2 ? (s1 - v) : a))); 1: s3 <= ($signed(s1) - w);  endcase
 assign s4 = (((4'sd7 != ($signed(s1) * j) ? s3 : s0) ^ $unsigned(s1)) - (11'(s2) ^ ({2{j}} + (b[(i%3)*8 +: 8] <= v ? a : w))));
 always_comb begin s5 = 0; for (int k=0;k<3;k++) begin if (v) s5 ^= $signed(a[k*8 +: 8]) * (b[k*8 +: 8]) >>> i; end end
 assign s6 = 8'(w);
 always_ff @(posedge clk) begin s7 <= (8'(16'sd2) | $unsigned(c)); if ({2{$unsigned(s1)}}) s7[6 +: 10] <= w; s7[1] <= {2{$unsigned(s1)}}; end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
