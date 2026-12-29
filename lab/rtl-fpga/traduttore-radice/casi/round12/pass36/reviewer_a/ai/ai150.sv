module ai150(input logic clk, rst_n, input logic [14:0] a, input logic signed [14:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [9:0] o0, output logic [7:0] o1, output logic [0:0] o2, output logic [9:0] o3, output logic [15:0] o4);
 logic signed [9:0] s0;
 logic [7:0] s1;
 logic [0:0] s2;
 logic signed [9:0] s3;
 logic [15:0] s4;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if (8'((8'sd1 << j))) s0 <= ($signed(a) | ((10'(i) > {b, a[12:7]} ? a : b[(i%3)*5 +: 5]) - ((j - a[(i%3)*5 +: 5]) - $unsigned(j)))); else s0 <= s0 + 1;
 always_comb begin s1 = '0; for (int k=0;k<8;k++) if ((w + $unsigned(c)) > k*3) begin s1 = 8'(k);  end end
 assign s2 = ((s1[3:1] + 10'(w)) >>> 5);
 always_ff @(posedge clk) begin s3 <= ((w + 32'd3) > 10'((v & {2{c}})) ? (((s2 == a ? c : s1[3:2]) <= ($signed(s0) > b ? a : s1) ? (w << i) : w) + i) : ((i + c) - {s2, i})); if (((((s2 == j[4:2] ? b : s2) <= b[(i%3)*5 +: 5] ? b : 5'(s1)) * v) <<< 5)) s3[3 +: 5] <= (a & (w >= (i >= s1 ? j : ($signed(s0) + a[14:10])) ? v : {3{s1}})); s3[2] <= ((((s2 == j[4:2] ? b : s2) <= b[(i%3)*5 +: 5] ? b : 5'(s1)) * v) <<< 5); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (~(s2)) s4 <= $signed(s0); else s4 <= ^(((($signed(j) <= s0[5:0] ? $signed(a) : w) * s2) <= 5'(($unsigned(s3) != $signed(s0) ? s0 : s3[8:7])) ? {$signed(j), j} : s3));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
