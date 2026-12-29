module ai143(input logic clk, rst_n, input logic [7:0] a, input logic signed [7:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [3:0] o0, output logic [2:0] o1, output logic [15:0] o2, output logic [15:0] o3, output logic [15:0] o4);
 logic [3:0] s0;
 logic [2:0] s1;
 logic [15:0] s2;
 logic [15:0] s3;
 logic signed [15:0] s4;
 assign s0 = i;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if (((v * ({i, s0} >> 2)) | 32'd2)) s1 <= {b, $unsigned(s0)}; else s1 <= ($unsigned(j) << 2);
 assign s2 = ((|(s1) + (s0 & a[(i%2)*4 +: 4])) * ((7'(j) + b) >> i));
 assign s3 = (({3{i}} ^ |((v + s1))) != ((c - 16'sd6) << i) ? ((s1 < (s2[10:7] ^ v) ? i : (v | i)) + v) : w);
 assign s4 = $signed(b);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
