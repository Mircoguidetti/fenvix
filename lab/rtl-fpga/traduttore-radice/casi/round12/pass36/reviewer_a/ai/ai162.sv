module ai162(input logic clk, ck2, rst_n, input logic [19:0] a, input logic signed [19:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [9:0] o0, output logic [4:0] o1, output logic [4:0] o2, output logic [19:0] o3, output logic [15:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [5:0] o7);
 logic signed [9:0] s0;
 logic signed [4:0] s1;
 logic signed [4:0] s2;
 logic [19:0] s3;
 logic signed [15:0] s4;
 logic signed [7:0] s5;
 logic signed [7:0] s6;
 logic signed [5:0] s7;
 assign s0 = (({3{i}} * w) * j);
 always_ff @(posedge clk) case (i[1:0]) 0: s1 <= ($unsigned(a) != (({2{s0}} & (w & w)) != ((i + a[18:11]) <<< 5) ? {i, s0[9:6]} : 10'({v, c})) ? !({2{c}}) : v); 1: s1 <= -((((j[3:2] + s0) * (c <= $unsigned(s0) ? a : $unsigned(s0))) ^ ((j + a) == i ? {2{c}} : {3{v}}))); default: s1 <= ((((w >> 5) + (w <= a[(i%4)*5 +: 5] ? w : $unsigned(a))) > s0 ? c[2:0] : {3{s0}}) != (v > 8'sd6 ? 4'd4 : {2{v}}) ? $signed(j) : (16'sd6 << j)); endcase
 assign s2 = (16'd6 + 8'(((s1 - s0[6:5]) + (s1[0:0] | s1))));
 assign s3 = s2;
 always_comb begin s4 = 0; for (int k=0;k<4;k++) begin if (1) s4 ^= $signed(b[k*5 +: 5]) * $signed(b[k*5 +: 5]); end end
 always_comb begin s5 = '0; for (int k=0;k<8;k++) if (({3{s2[1:0]}} != v ? b : $signed(s0)) > k*3) begin s5 = 8'(k); break; end end
 always_comb begin s6 = '0; for (int k=0;k<8;k++) if ((((8'($signed(s2)) + s2) & (a + v)) != (({3{i}} << i) + ~((s5 >= i ? $signed(s1) : $signed(c)))) ? 8'd3 : (4'sd2 != 16'd3 ? {3{b[17:13]}} : (&(s5) & ($unsigned(j) == w ? w : s5)))) > k*3) begin s6 = 8'(k);  end end
 assign s7 = 8'sd5;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
