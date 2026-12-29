module ai158(input logic clk, rst_n, input logic [7:0] a, input logic signed [7:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [0:0] o0, output logic [4:0] o1, output logic [7:0] o2, output logic [7:0] o3);
 logic signed [0:0] s0;
 logic [4:0] s1;
 logic signed [7:0] s2;
 logic [7:0] s3;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if (4'((({w, b} * a) > j ? ~(($signed(b) < w ? w : w)) : {b, j[1:0]}))) s0 <= ((((a << i) >>> i) * 8'sd7) != 32'd1 ? 4'(v) : ((!(c) == (b << j) ? (i <<< j) : j[2:2]) + ((a > $signed(c) ? j : j) - {w, w}))); else s0 <= s0 + 1;
 assign s1 = {2{i}};
 assign s2 = i;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if ((((32'sd0 << 2) + ({s2, w} ^ s0)) * $unsigned(c))) s3 <= ({b[(i%2)*4 +: 4], s1} != 8'd0 ? (32'sd2 * (^(s0) * s0)) : (({2{j}} > (s2[5:4] | $signed(j)) ? v : (j | s1[2:1])) - s2)); else s3 <= s3 + 1;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
