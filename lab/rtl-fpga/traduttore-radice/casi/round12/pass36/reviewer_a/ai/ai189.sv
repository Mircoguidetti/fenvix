module ai189(input logic clk, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [13:0] o0, output logic [15:0] o1, output logic [6:0] o2, output logic [2:0] o3, output logic [31:0] o4);
 logic signed [13:0] s0;
 logic signed [15:0] s1;
 logic signed [6:0] s2;
 logic [2:0] s3;
 logic [31:0] s4;
 logic [31:0] m4 [16];
 always_ff @(posedge clk) case (i[1:0]) 0: s0 <= i; 1: s0 <= (((c - ~(b)) >> j) & ((^(w) | (v ^ a[(i%4)*7 +: 7])) >> i)); default: s0 <= (7'((v - c[6:2])) ^ ((($unsigned(c) - $signed(j)) | &(a[(i%4)*7 +: 7])) & 32'd0)); endcase
 always_comb begin s1 = 0; for (int k=0;k<4;k++) begin if (1) s1 ^= $signed(b[k*7 +: 7]) * $signed(b[k*7 +: 7]) + k; end end
 assign s2 = ($signed(j) >> j);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if ((s2 >>> 2)) s3 <= 10'(i); else s3 <= s3 - (((~(|(s0)) < ~(|(s1)) ? ($signed(j) * s1) : ((s0 < j ? $unsigned(s1) : b) * ~(s2[3:0]))) > 32'sd3 ? {s1, w} : c));
 always_ff @(posedge clk) if (w)  begin m4[a[3:0]] <= i; end
 always_ff @(posedge clk) if (v) s4 <= m4[4'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
