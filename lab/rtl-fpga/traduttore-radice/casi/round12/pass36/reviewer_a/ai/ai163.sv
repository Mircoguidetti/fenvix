module ai163(input logic clk, rst_n, input logic [26:0] a, input logic signed [26:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [2:0] o0, output logic [2:0] o1, output logic [7:0] o2, output logic [17:0] o3, output logic [9:0] o4);
 logic signed [2:0] s0;
 logic [2:0] s1;
 logic signed [7:0] s2;
 logic signed [17:0] s3;
 logic [9:0] s4;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if ((v - (j * ((v << 9) - (b + c))))) s0 <= |(b); else s0 <= b[22:22];
 assign s1 = {2{s0}};
 always_comb begin s2 = '0; for (int k=0;k<8;k++) if (((({s1, $signed(j)} == {a, i} ? 9'(w) : w) ^ (9'(s0) > (c * i) ? (s1 * b) : (s1 == s1 ? $signed(j) : s1))) != {$unsigned(c), s0} ? a : (((b * v) & (j + i)) * ((w <<< i) & (s0 << 9)))) > k*3) begin s2 = 8'(k);  end end
 always_comb begin s3 = 0; for (int k=0;k<3;k++) begin if (v) s3 ^= $signed(a[k*9 +: 9]) * $unsigned(b[k*9 +: 9]) + k; end end
 always_ff @(posedge clk) case (i[1:0]) 0: s4 <= (4'd3 + ((4'd5 - |(s0)) == v ? s0 : ((s1 + v) << 9))); 1: s4 <= (18'($unsigned(a)) * ({3{s0}} + (j & 18'(w)))); default: s4 <= {b, w}; endcase
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
