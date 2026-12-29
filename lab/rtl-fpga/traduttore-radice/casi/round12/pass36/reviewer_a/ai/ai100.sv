module ai100(input logic clk, ck2, rst_n, input logic [14:0] a, input logic signed [14:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [5:0] o1, output logic [9:0] o2, output logic [7:0] o3, output logic [4:0] o4, output logic [15:0] o5, output logic [19:0] o6);
 logic [15:0] s0;
 logic [15:0] m0 [4];
 logic [5:0] s1;
 logic l1; wire g1;
 logic signed [9:0] s2;
 logic l2; wire g2;
 logic [7:0] s3;
 logic [4:0] s4;
 logic [15:0] s5;
 logic [15:0] m5 [8];
 logic [19:0] s6;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%15]) m0[2'(j)][k*8 +: 8] <= 8'(((8'd3 <= {i, c} ? (({2{w}} << 5) * !(a[14:2])) : -($unsigned(a)))) >> (8*k)); end
 assign s0 = m0[2'(i)];
 always_latch if (!ck2) l1 = i; assign g1 = ck2 & l1; always_ff @(posedge g1) s1 <= (((i == (v <= v ? $signed(a) : w) ? {w, $signed(s0)} : 10'(v)) << i) + (|((v + s0)) == i ? (c[4:2] >= 5'(c) ? (i * c) : j) : 10'(w)));
 always_latch if (!clk) l2 = $unsigned(a); assign g2 = clk & l2; always_ff @(posedge g2) s2 <= ({w, s0} + {b, a});
 always_comb begin s3 = '0; for (int k=0;k<8;k++) if ((4'sd3 | (($signed(b) <= (a[(i%3)*5 +: 5] * b) ? (s2[2:2] + s1) : (i * s2)) << i)) > k*3) begin s3 = 8'(k);  end end
 assign s4 = ((j - (32'd6 ^ ~(s3))) + (((s3 >> j) * (v + s0)) - {b[13:12], $signed(s3)}));
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%15]) m5[3'(j)][k*8 +: 8] <= 8'((4'sd2) >> (8*k)); end
 assign s5 = m5[3'(i)];
 always_ff @(posedge clk) case (i[1:0]) 0: s6 <= (({3{a[14:8]}} - ($signed(s5) <<< i)) - 16'sd4); 1: s6 <= $signed(s2);  endcase
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
