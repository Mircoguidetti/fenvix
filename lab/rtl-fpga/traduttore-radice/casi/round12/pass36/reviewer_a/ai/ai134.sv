module ai134(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [11:0] o0, output logic [2:0] o1, output logic [15:0] o2, output logic [11:0] o3, output logic [23:0] o4, output logic [7:0] o5, output logic [19:0] o6, output logic [11:0] o7);
 logic [11:0] s0;
 logic l0; wire g0;
 logic [2:0] s1;
 logic [15:0] s2;
 logic [15:0] m2 [16];
 logic signed [11:0] s3;
 logic signed [23:0] s4;
 logic [7:0] s5;
 logic [7:0] m5 [4];
 logic signed [19:0] s6;
 logic l6; wire g6;
 logic [11:0] s7;
 always_latch if (!clk) l0 = b; assign g0 = clk & l0; always_ff @(posedge g0) s0 <= ({a[16:15], i} > ({2{a}} * {3{$unsigned(c)}}) ? ((32'd4 << j) != 24'(&(v)) ? (12'(b[8:3]) - 12'(c)) : v) : ({i, b} >>> i));
 assign s1 = $signed(c);
 always_ff @(posedge clk) if (w)  begin m2[4'(j)] <= c; end
 always_ff @(posedge clk) if (v) s2 <= m2[b[3:0]];
 assign s3 = a;
 always_comb begin s4 = 0; for (int k=0;k<2;k++) begin if (1) s4 ^= $signed(b[k*12 +: 12]) * $unsigned(b[k*12 +: 12]) >>> i; end end
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%24]) m5[a[1:0]][k*8 +: 8] <= 8'((s1) >> (8*k)); end
 always_ff @(posedge clk) if (v) s5 <= m5[2'(i)];
 always_latch if (!clk) l6 = s2; assign g6 = clk & l6; always_ff @(posedge g6) s6 <= ({3{$signed(s2)}} ^ 32'sd7);
 assign s7 = ((((s2 > $signed(s2) ? s1 : s2) ^ w) >= (i | (s6[19:15] & $signed(s6))) ? ((c << 12) - (s0 >> 2)) : s4) + ((s2 - (s3 << j)) <<< j));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
