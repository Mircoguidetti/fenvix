module ai3(input logic clk, ck2, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [6:0] o0, output logic [13:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [13:0] o4, output logic [64:0] o5);
 logic signed [6:0] s0;
 logic l0; wire g0;
 logic signed [13:0] s1;
 logic l1; wire g1;
 logic signed [7:0] s2;
 logic [7:0] s3;
 logic [7:0] m3 [4];
 logic signed [13:0] s4;
 logic [64:0] s5;
 always_latch if (!clk) l0 = w; assign g0 = clk & l0; always_ff @(posedge g0) s0 <= (((14'(b) - (i * $signed(b))) * (w + (w + i))) - {2{c}});
 always_latch if (!clk) l1 = $signed(s0); assign g1 = clk & l1; always_ff @(posedge g1) s1 <= ({v, w} ^ (14'({2{v}}) >>> j));
 always_comb begin s2 = '0; for (int k=0;k<8;k++) if (b > k*3) begin s2 = 8'(k); break; end end
 always_ff @(posedge clk) if (w)  begin m3[2'(j)] <= ((|((j - $unsigned(a))) + 16'sd0) <= ({3{w}} * (!($unsigned(s2)) * 8'd6)) ? {3{s1}} : ({3{a}} == (s3 << 2) ? (32'sd0 + {3{s3}}) : ((v | w) + {2{j}}))); end
 always_ff @(posedge clk) if (v) s3 <= m3[b[1:0]];
 assign s4 = ((v >> 7) * s0[5:4]);
 assign s5 = (v ^ {$signed(c), s4[10:6]});
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
