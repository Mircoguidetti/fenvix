module ai185(input logic clk, rst_n, input logic [9:0] a, input logic signed [9:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [5:0] o0, output logic [19:0] o1, output logic [15:0] o2, output logic [0:0] o3, output logic [15:0] o4);
 logic [5:0] s0;
 logic [19:0] s1;
 logic [15:0] s2;
 logic l2; wire g2;
 logic [0:0] s3;
 logic signed [15:0] s4;
 assign s0 = ((($signed(j) & {c, j}) & ((c * i) == b ? (i < b[8:1] ? i : b[8:6]) : v)) + (({2{a}} | 8'sd4) != (j[0:0] < (j - b[7:7]) ? (w - i) : ($signed(c) == i ? v : v)) ? 8'sd6 : ((w - c) | 8'(w))));
 always_ff @(posedge clk) begin s1 <= 16'd3; if ((((32'd0 >>> 5) >> 5) ^ (s0 - {2{a}}))) s1[4 +: 10] <= ((10'((b != i ? $signed(j) : $signed(b))) >= {2{v}} ? (5'($signed(a)) < ($unsigned(a) * i) ? {$signed(c), i} : (a[9:7] >> j)) : ((b[(i%2)*5 +: 5] - w) >> 5)) + |(({v, w} & j[2:1]))); s1[6] <= (((32'd0 >>> 5) >> 5) ^ (s0 - {2{a}})); end
 always_latch if (!clk) l2 = a; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= 10'(10'((v - i)));
 assign s3 = (10'((s1[13:10] > (w != w ? $unsigned(s2) : $unsigned(s2)) ? w : (j[1:0] << 5))) - 8'({2{i}}));
 assign s4 = (s1[7:0] | ($unsigned(s1) == w ? 32'd5 : {$unsigned(s0), w}));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
