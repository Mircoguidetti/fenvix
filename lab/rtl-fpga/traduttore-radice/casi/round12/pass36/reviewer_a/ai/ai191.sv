module ai191(input logic clk, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [19:0] o0, output logic [8:0] o1, output logic [9:0] o2, output logic [7:0] o3, output logic [2:0] o4, output logic [9:0] o5, output logic [15:0] o6, output logic [7:0] o7);
 logic [19:0] s0;
 logic signed [8:0] s1;
 logic signed [9:0] s2;
 logic l2; wire g2;
 logic signed [7:0] s3;
 logic signed [2:0] s4;
 logic [9:0] s5;
 logic l5; wire g5;
 logic [15:0] s6;
 logic [7:0] s7;
 assign s0 = ((((i + v) & {$signed(a), $signed(j)}) >>> 2) | ({a, w} & $unsigned(j)));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if (16'sd7) s1 <= ((((i >= c ? $unsigned(b) : b[(i%4)*9 +: 9]) ^ (a * $signed(a))) + (~(v) ^ 8'sd6)) - ({3{v}} == |((b[23:17] & s0)) ? b : ((a >>> 2) + 12'(i)))); else s1 <= 12'(a);
 always_latch if (!clk) l2 = $signed(j); assign g2 = clk & l2; always_ff @(posedge g2) s2 <= (({2{s1}} ^ s0) - ({s0, i} * ((b[20:4] + $unsigned(s0)) + ($signed(s1) * b))));
 always_comb begin s3 = '0; for (int k=0;k<8;k++) if ((32'd3 > 18'({2{$signed(j)}}) ? (({2{$signed(j)}} <= 18'(s2) ? a : s0) + |((s2 + i))) : ((12'($signed(s0)) + {s1, i}) - s2[7:7])) > k*3) begin s3 = 8'(k);  end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (c) s4 <= ($signed(s1) + (32'd6 * ($signed(s3) ^ 16'sd7))); else s4 <= s4 + 1;
 always_latch if (!clk) l5 = s0[14:6]; assign g5 = clk & l5; always_ff @(posedge g5) s5 <= ((^(($signed(j) < s2[2:1] ? s1 : s0[15:15])) >> j) | {3{w}});
 assign s6 = ({s3, w} + 18'(s3));
 always_comb begin s7 = '0; for (int k=0;k<8;k++) if ((4'd6 + &(a)) > k*3) begin s7 = 8'(k); break; end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
