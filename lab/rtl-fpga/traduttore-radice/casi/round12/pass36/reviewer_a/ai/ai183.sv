module ai183(input logic clk, ck2, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [3:0] o0, output logic [19:0] o1, output logic [15:0] o2, output logic [3:0] o3, output logic [2:0] o4, output logic [7:0] o5);
 logic signed [3:0] s0;
 logic signed [19:0] s1;
 logic l1; wire g1;
 logic signed [15:0] s2;
 logic signed [3:0] s3;
 logic signed [2:0] s4;
 logic l4; wire g4;
 logic [7:0] s5;
 logic [7:0] m5 [16];
 always_ff @(posedge ck2) begin s0 <= w; if ((({$signed(j), w} >= (16'sd6 | (a >> 2)) ? (|(v) & (a * c)) : (c * (i != v ? b : c))) * j)) s0 <= ~((~((v * a)) >>> 4)); end
 always_latch if (!clk) l1 = a; assign g1 = clk & l1; always_ff @(posedge g1) s1 <= $unsigned(s0);
 always_comb begin s2 = 0; for (int k=0;k<4;k++) begin if (v) s2 -= $signed(a[k*4 +: 4]) * $unsigned(a[k*4 +: 4]) >>> i; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if (w) s3 <= s1; else s3 <= s3 - ({i, $unsigned(s1)});
 always_latch if (!ck2) l4 = $signed(s0); assign g4 = ck2 & l4; always_ff @(posedge g4) s4 <= ~(i);
 always_ff @(posedge ck2) if (w)  begin m5[4'(j)] <= {2{i}}; end
 always_ff @(posedge ck2) if (v) s5 <= m5[b[3:0]];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
