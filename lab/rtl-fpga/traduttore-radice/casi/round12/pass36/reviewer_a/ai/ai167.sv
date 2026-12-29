module ai167(input logic clk, rst_n, input logic [13:0] a, input logic signed [13:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [19:0] o0, output logic [6:0] o1, output logic [13:0] o2, output logic [15:0] o3, output logic [13:0] o4, output logic [15:0] o5, output logic [13:0] o6);
 logic [19:0] s0;
 logic [6:0] s1;
 logic [13:0] s2;
 logic l2; wire g2;
 logic signed [15:0] s3;
 logic [13:0] s4;
 logic signed [15:0] s5;
 logic [13:0] s6;
 always_ff @(negedge clk) case (i[1:0]) 0: s0 <= !(({j, i} >= {b, v} ? w : {3{b}})); 1: s0 <= ~(v);  endcase
 assign s1 = (c[5:2] > {3{b}} ? b : 7'(((w + v) + s0[17:15])));
 always_latch if (!clk) l2 = $signed(s2); assign g2 = clk & l2; always_ff @(posedge g2) s2 <= 16'sd6;
 always_ff @(posedge clk) begin s3 <= ((c * {2{$unsigned(b)}}) | !((32'sd0 >> i))); if ((^(10'({c, $signed(s2)})) & (((s2 << 2) | 16'sd7) + |(w)))) s3 <= s1; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (((7'((s1 * i)) - {3{s3}}) | (14'((s0 & $signed(c))) + (14'($signed(s1)) > (s2[12:0] < b ? s1 : $unsigned(s1)) ? ($signed(s2) & b) : ($unsigned(s2) >> i))))) s4 <= 32'd1; else s4 <= s4 + 1;
 always_comb begin s5 = 0; for (int k=0;k<2;k++) begin if (1) s5 += $signed(a[k*7 +: 7]) * $signed(b[k*7 +: 7]) + k; end end
 assign s6 = 14'(8'd4);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
