module ai1(input logic clk, ck2, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [64:0] o0, output logic [63:0] o1, output logic [15:0] o2, output logic [63:0] o3);
 logic [64:0] s0;
 logic signed [63:0] s1;
 logic [15:0] s2;
 logic [15:0] m2 [8];
 logic [63:0] s3;
 always_ff @(posedge ck2) begin s0 <= ((($signed(a) >= (a[15:4] & $unsigned(a)) ? a[12:0] : (v >> 8)) <<< j) ^ 8'd4); if ({3{a[(i%2)*8 +: 8]}}) s0 <= 16'({$unsigned(j), a}); end
 assign s1 = 32'd0;
 always_ff @(posedge ck2) if (w)  begin m2[a[2:0]] <= s0; end
 assign s2 = m2[b[2:0]];
 always_ff @(posedge clk) begin s3 <= ((({s2[8:6], c} + (s1 == s2 ? s0 : a)) * {$signed(s1), i}) < (((w ^ a) ^ (i * b[(i%2)*8 +: 8])) | s0) ? ^(s2) : 8'd4); if ({3{$signed(s0)}}) s3 <= c; end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
