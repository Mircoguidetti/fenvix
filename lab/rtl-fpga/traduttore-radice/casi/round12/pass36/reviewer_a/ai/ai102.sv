module ai102(input logic clk, ck2, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [13:0] o0, output logic [15:0] o1, output logic [7:0] o2, output logic [15:0] o3, output logic [15:0] o4);
 logic signed [13:0] s0;
 logic signed [15:0] s1;
 logic [7:0] s2;
 logic signed [15:0] s3;
 logic signed [15:0] s4;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if (4'sd6) s0 <= (c[6:4] >>> j); else s0 <= ((8'sd0 * ((b[(i%4)*7 +: 7] * j) - ($signed(a) <<< j))) == (({$unsigned(b), b} - (i - w)) ^ ((i * i) >> j)) ? ({2{i}} - 7'(($signed(j) + i))) : 7'((b + j)));
 always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) s1 <= '0; else if ((((8'd1 - i) - (^(w) <= ($unsigned(j) > i ? v : b[27:24]) ? {2{s0}} : j)) + $unsigned(s0))) s1 <= (((8'd3 + (s0[13:3] & $signed(c))) != ({s0, j} & w) ? 10'(b[16:15]) : {j[1:0], a[22:21]}) * (((v - s0[13:2]) + 16'sd7) & $signed(s0))); else s1 <= s1 + 1;
 always_comb begin s2 = '0; for (int k=0;k<8;k++) if (10'(16'sd4) > k*3) begin s2 = 8'(k);  end end
 always_comb begin s3 = 0; for (int k=0;k<4;k++) begin if (1) s3 ^= $signed(a[k*7 +: 7]) * $signed(b[k*7 +: 7]) >>> i; end end
 always_comb begin s4 = 0; for (int k=0;k<4;k++) begin if (1) s4 -= $signed(a[k*7 +: 7]) * $unsigned(b[k*7 +: 7]) + k; end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
