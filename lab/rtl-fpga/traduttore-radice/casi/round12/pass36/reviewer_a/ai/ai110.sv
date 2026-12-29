module ai110(input logic clk, rst_n, input logic [26:0] a, input logic signed [26:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [17:0] o0, output logic [31:0] o1, output logic [17:0] o2, output logic [8:0] o3, output logic [19:0] o4);
 logic [17:0] s0;
 logic [31:0] s1;
 logic [31:0] m1 [4];
 logic signed [17:0] s2;
 logic [8:0] s3;
 logic l3; wire g3;
 logic signed [19:0] s4;
 logic l4; wire g4;
 always_ff @(posedge clk) begin s0 <= ((((v * b) >>> 9) >> 2) <= (({3{$unsigned(c)}} * i) * (^(b) * w)) ? ~(((i >= c[8:4] ? $unsigned(c) : w) + a)) : $unsigned(b)); if (b[22:3]) s0 <= a; end
 always_ff @(posedge clk) if (w)  begin m1[2'(j)] <= ((((b + a) << j) >= {3{$signed(s1)}} ? 32'sd4 : {c, $unsigned(s1)}) >= ((8'sd6 == $signed(c) ? c : w) << j) ? s0 : (w < b ? {b, v} : 8'sd6)); end
 assign s1 = m1[2'(i)];
 always_comb begin s2 = 0; for (int k=0;k<3;k++) begin if (1) s2 ^= $signed(a[k*9 +: 9]) * $signed(a[k*9 +: 9]) >>> i; end end
 always_latch if (!clk) l3 = c; assign g3 = clk & l3; always_ff @(posedge g3) s3 <= {3{$signed(s1)}};
 always_latch if (!clk) l4 = s3; assign g4 = clk & l4; always_ff @(posedge g4) s4 <= (-(((s0[14:0] ^ v) | 18'(s1))) * (|(^(w)) - (a - ($signed(a) * s0))));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
