module ai7(input logic clk, ck2, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [59:0] o0, output logic [59:0] o1, output logic [0:0] o2, output logic [2:0] o3);
 logic signed [59:0] s0;
 logic [59:0] s1;
 logic signed [0:0] s2;
 logic [2:0] s3;
 assign s0 = ((j - (a[19:1] - 15'(a[12:12]))) & w);
 assign s1 = ({c, i} * (((s0 ^ s0) & (i <= v ? b : v)) >= ({2{s0[58:56]}} ^ (s0 >>> 2)) ? ((j[3:2] << 12) ^ s0) : ((j & s0) - ($signed(c) * w))));
 assign s2 = i;
 always_ff @(posedge clk) case (i[1:0]) 0: s3 <= 4'sd6; 1: s3 <= ((($unsigned(s1) + ($signed(s0) + w)) + $unsigned(b)) - v);  endcase
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
