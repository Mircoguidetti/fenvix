module ai169(input logic clk, rst_n, input logic [19:0] a, input logic signed [19:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [4:0] o0, output logic [7:0] o1, output logic [4:0] o2, output logic [4:0] o3, output logic [4:0] o4, output logic [15:0] o5, output logic [2:0] o6, output logic [19:0] o7);
 logic [4:0] s0;
 logic [7:0] s1;
 logic signed [4:0] s2;
 logic signed [4:0] s3;
 logic signed [4:0] s4;
 logic signed [15:0] s5;
 logic signed [2:0] s6;
 logic l6; wire g6;
 logic signed [19:0] s7;
 always_ff @(posedge clk) begin s0 <= ({w, c} & {j, i}); if ((((b - ^(v)) & (v - {b, $signed(c)})) | |(((i != b ? i : $unsigned(a)) - ($signed(a) + w))))) s0 <= 8'sd3; end
 always_comb begin s1 = '0; for (int k=0;k<8;k++) if ((16'd3 - j) > k*3) begin s1 = 8'(k);  end end
 assign s2 = (s1[4:3] > ((10'(b) <= (s1 | s1[7:4]) ? b[(i%4)*5 +: 5] : w) + w) ? (4'd5 << j) : (((s1[2:2] + $signed(b)) * |(b[(i%4)*5 +: 5])) >> 5));
 always_ff @(posedge clk) begin s3 <= ^(({3{s1[1:0]}} + 16'sd5)); if (({3{s2[4:2]}} < ({$signed(s2), s0} >> i) ? (({a, j[2:1]} - (i < v ? j : w)) - 16'sd4) : {v, w})) s3 <= ((10'(&($signed(c))) + ((c[3:1] != a ? v : w) < ~(a) ? 10'(s0) : i)) != {2{$signed(s0)}} ? (c[4:2] | (5'(w) != {3{s2}} ? {a, w} : (s0 >>> 2))) : w); end
 always_ff @(posedge clk) case (i[1:0]) 0: s4 <= ((((s0 & c[1:0]) > ($signed(j) << i) ? (i == s1 ? $unsigned(j) : s2) : s0[3:2]) - (32'sd4 ^ 5'(i))) + c[2:0]); 1: s4 <= ((({2{i}} + $unsigned(s0)) <<< 5) - {$signed(s0), $unsigned(s0)});  endcase
 always_comb begin s5 = 0; for (int k=0;k<4;k++) begin if (1) s5 -= $signed(a[k*5 +: 5]) * $signed(b[k*5 +: 5]); end end
 always_latch if (!clk) l6 = j[2:2]; assign g6 = clk & l6; always_ff @(posedge g6) s6 <= ((i < ((s3 - a[3:1]) <= s1 ? (w * i) : (j[2:0] - $unsigned(s5))) ? s2 : ({b, c} + ($signed(s5) - $signed(s3)))) - -(({i, s3[2:0]} > {2{w}} ? (s1 | s3) : s0)));
 always_ff @(posedge clk) begin s7 <= 16'sd7; if (((s5 <<< j) << 2)) s7 <= $unsigned(s3); end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
