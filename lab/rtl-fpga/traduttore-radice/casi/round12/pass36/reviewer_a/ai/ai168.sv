module ai168(input logic clk, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [6:0] o0, output logic [6:0] o1, output logic [13:0] o2, output logic [6:0] o3, output logic [15:0] o4, output logic [2:0] o5, output logic [7:0] o6);
 logic signed [6:0] s0;
 logic [6:0] s1;
 logic signed [13:0] s2;
 logic l2; wire g2;
 logic [6:0] s3;
 logic signed [15:0] s4;
 logic [2:0] s5;
 logic [7:0] s6;
 logic [7:0] m6 [6];
 assign s0 = (j - (!((a ^ $unsigned(j))) + &({3{i}})));
 assign s1 = ((({v, c[3:3]} * i) + 32'd1) > {3{s0}} ? $unsigned(s0) : {s0, c[2:1]});
 always_latch if (!clk) l2 = $signed(c); assign g2 = clk & l2; always_ff @(posedge g2) s2 <= 4'sd0;
 always_ff @(posedge clk) case (i[1:0]) 0: s3 <= 4'd4; 1: s3 <= (s1 <= 32'sd5 ? (7'((j ^ b)) << 2) : (-(32'sd0) >> j));  endcase
 always_comb begin s4 = 0; for (int k=0;k<4;k++) begin if (1) s4 ^= $signed(b[k*7 +: 7]) * (b[k*7 +: 7]) + k; end end
 always_ff @(negedge clk) case (i[1:0]) 0: s5 <= (a[10:2] + {b, w}); 1: s5 <= |({s3, v});  endcase
 always_ff @(posedge clk) if (w) if (32'(3'(j)) < 6) begin m6[3'(j)] <= s5; end
 assign s6 = m6[3'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
