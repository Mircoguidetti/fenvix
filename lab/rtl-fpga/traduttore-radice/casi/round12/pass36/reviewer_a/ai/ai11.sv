module ai11(input logic clk, rst_n, input logic [131:0] a, input logic signed [131:0] b, input logic signed [32:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [164:0] o0, output logic [164:0] o1, output logic [164:0] o2, output logic [164:0] o3, output logic [65:0] o4, output logic [7:0] o5, output logic [63:0] o6);
 logic signed [164:0] s0;
 logic signed [164:0] s1;
 logic signed [164:0] s2;
 logic [164:0] s3;
 logic signed [65:0] s4;
 logic [7:0] s5;
 logic [63:0] s6;
 always_ff @(posedge clk) begin s0 <= -(j); if (((b[127:127] - (4'd5 & ($signed(j) + c))) + {a, a})) s0 <= (i - (!(i) * ({a, $signed(b)} >>> 33))); end
 assign s1 = (((w - b) - (s0 == c ? (i | a) : (b * j))) << 2);
 assign s2 = (16'd7 * {3{s0}});
 assign s3 = 36'(8'sd3);
 always_comb begin s4 = 0; for (int k=0;k<4;k++) begin if (v) s4 += $signed(b[k*33 +: 33]) * $signed(b[k*33 +: 33]) + k; end end
 always_comb begin s5 = '0; for (int k=0;k<8;k++) if (32'd6 > k*3) begin s5 = 8'(k);  end end
 assign s6 = c;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
