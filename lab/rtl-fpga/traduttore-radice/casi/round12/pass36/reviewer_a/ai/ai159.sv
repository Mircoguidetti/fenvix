module ai159(input logic clk, rst_n, input logic [31:0] a, input logic signed [31:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [8:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [19:0] o3, output logic [7:0] o4);
 logic [8:0] s0;
 logic [7:0] s1;
 logic [7:0] s2;
 logic [19:0] s3;
 logic [7:0] s4;
 always_ff @(posedge clk) begin s0 <= b; if ({b, w}) s0 <= ((v - (16'd3 + (i >>> i))) != w ? (b <= {j, a} ? ((c[3:2] - i) - v) : w) : 16'd4); end
 assign s1 = (~(j[3:2]) <<< j);
 assign s2 = ((({s0, c} >>> 2) + {2{$unsigned(b)}}) ^ !((8'($signed(c)) >>> j)));
 always_ff @(posedge clk) begin s3 <= (8'd7 - (((b < $signed(s1) ? s1[7:0] : s1) * (a[(i%4)*8 +: 8] > b ? a[28:16] : $signed(b))) - ^(j[2:2]))); if (a) s3[5 +: 10] <= 16'((s2 + s0)); s3[6] <= a; end
 assign s4 = $signed(s0);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
