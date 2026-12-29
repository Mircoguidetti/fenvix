module ai2(input logic clk, rst_n, input logic [7:0] a, input logic signed [7:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [3:0] o0, output logic [7:0] o1, output logic [19:0] o2, output logic [15:0] o3);
 logic signed [3:0] s0;
 logic [7:0] s1;
 logic signed [19:0] s2;
 logic signed [15:0] s3;
 always_ff @(posedge clk) case (i[1:0]) 0: s0 <= w; 1: s0 <= ((((i * $unsigned(j)) * 4'sd5) - 8'((b[2:1] + b))) * (((i * w) ^ (i + i)) & (7'(w) - ^(v)))); default: s0 <= ((16'sd4 - ({3{$signed(c)}} - ($signed(j) ^ w))) != j[2:1] ? (7'(c) >> i) : ((c > (a >>> 2) ? 8'sd0 : (b + j[2:2])) | (i + 8'(v)))); endcase
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if (&(j)) s1 <= -((((v + $unsigned(s0)) != a ? s0[1:0] : 32'sd4) - ((v <<< 2) * (w < b ? $signed(c) : a)))); else s1 <= s1 + 1;
 assign s2 = ((((b < v ? b : a[(i%2)*4 +: 4]) - 32'sd5) | (!(w) | (s0 + b[4:4]))) - ({2{w}} - 7'({2{$unsigned(c)}})));
 always_comb begin s3 = 0; for (int k=0;k<2;k++) begin if (v) s3 += $signed(a[k*4 +: 4]) * (a[k*4 +: 4]) >>> i; end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
