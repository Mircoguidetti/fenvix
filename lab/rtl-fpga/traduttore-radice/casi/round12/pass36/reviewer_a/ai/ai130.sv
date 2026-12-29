module ai130(input logic clk, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [23:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [15:0] o3, output logic [23:0] o4, output logic [23:0] o5, output logic [19:0] o6);
 logic signed [23:0] s0;
 logic signed [7:0] s1;
 logic [7:0] s2;
 logic [15:0] s3;
 logic [15:0] m3 [4];
 logic signed [23:0] s4;
 logic signed [23:0] s5;
 logic [19:0] s6;
 logic l6; wire g6;
 always_comb begin s0 = 0; for (int k=0;k<3;k++) begin if (v) s0 ^= $signed(a[k*12 +: 12]) * $unsigned(b[k*12 +: 12]); end end
 always_comb begin s1 = '0; for (int k=0;k<8;k++) if ((((i >>> 12) + {3{c}}) <<< 12) > k*3) begin s1 = 8'(k);  end end
 always_comb begin s2 = '0; for (int k=0;k<8;k++) if ((((($unsigned(c) * j) * {$signed(b), w}) <<< 12) - (-(b) * ((j & c) <<< j))) > k*3) begin s2 = 8'(k);  end end
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%36]) m3[a[1:0]][k*8 +: 8] <= 8'((s2) >> (8*k)); end
 always_ff @(posedge clk) if (v) s3 <= m3[2'(i)];
 always_ff @(posedge clk) case (i[1:0]) 0: s4 <= s3; 1: s4 <= ($signed(s0) & ({v, $signed(c)} - (c | !(b)))); default: s4 <= {w, b}; endcase
 always_comb begin s5 = 0; for (int k=0;k<3;k++) begin if (v) s5 -= $signed(a[k*12 +: 12]) * $unsigned(a[k*12 +: 12]) >>> i; end end
 always_latch if (!clk) l6 = $signed(s5); assign g6 = clk & l6; always_ff @(posedge g6) s6 <= ($signed(s5) & w);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
