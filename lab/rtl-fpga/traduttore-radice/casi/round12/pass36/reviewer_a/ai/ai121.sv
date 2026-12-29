module ai121(input logic clk, ck2, rst_n, input logic [31:0] a, input logic signed [31:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [15:0] o1, output logic [0:0] o2, output logic [8:0] o3, output logic [19:0] o4);
 logic signed [15:0] s0;
 logic [15:0] s1;
 logic [15:0] m1 [4];
 logic signed [0:0] s2;
 logic signed [8:0] s3;
 logic [19:0] s4;
 always_comb begin s0 = 0; for (int k=0;k<4;k++) begin if (v) s0 -= $signed(a[k*8 +: 8]) * $unsigned(a[k*8 +: 8]); end end
 always_ff @(posedge clk) if (w)  begin m1[a[1:0]] <= w; end
 always_ff @(posedge clk) if (v) s1 <= m1[2'(i)];
 assign s2 = ((i * ((a << 8) ^ (s0 * a[31:13]))) + (c + s0[13:1]));
 assign s3 = c;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (8'sd0) s4 <= v; else s4 <= s4 - (((((w + a) - (s0 + b)) < s1[12:7] ? (!(v) | 4'sd4) : ((v < $unsigned(s3) ? s1 : i) ^ s1[10:9])) | {s0, s3[6:3]}));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
