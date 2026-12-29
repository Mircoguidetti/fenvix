module ai103(input logic clk, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [23:0] o0, output logic [19:0] o1, output logic [31:0] o2, output logic [11:0] o3, output logic [12:0] o4);
 logic signed [23:0] s0;
 logic [19:0] s1;
 logic l1; wire g1;
 logic [31:0] s2;
 logic [31:0] m2 [16];
 logic [11:0] s3;
 logic signed [12:0] s4;
 logic l4; wire g4;
 always_comb begin s0 = 0; for (int k=0;k<3;k++) begin if (1) s0 ^= $signed(a[k*12 +: 12]) * $unsigned(a[k*12 +: 12]) >>> i; end end
 always_latch if (!clk) l1 = $unsigned(j); assign g1 = clk & l1; always_ff @(posedge g1) s1 <= ~((a - ((w + i) >> j)));
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<4;k++) if (a[k%36]) m2[4'(j)][k*8 +: 8] <= 8'((c) >> (8*k)); end
 assign s2 = m2[b[3:0]];
 always_ff @(posedge clk) begin s3 <= ({s0[11:2], s0[21:3]} - (32'd6 != (($signed(s0) <= a ? s2 : c[6:6]) - (c[7:5] & s0)) ? 12'(4'd5) : s0[2:2])); if (4'sd0) s3 <= (((($signed(s2) | s1) >= 4'd7 ? (w - s0[23:21]) : $unsigned(s0)) ^ s2) <<< i); end
 always_latch if (!clk) l4 = $signed(s4); assign g4 = clk & l4; always_ff @(posedge g4) s4 <= (({j[4:1], s1} <= ((i * $unsigned(s2)) <= j[4:2] ? 32'd6 : (j > $signed(s1) ? i : w)) ? b[34:20] : {s3, $signed(s0)}) <= (32'sd4 != {2{s0}} ? ((s0[9:8] * c) << 2) : 24'(v)) ? 4'sd7 : {2{v}});
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
