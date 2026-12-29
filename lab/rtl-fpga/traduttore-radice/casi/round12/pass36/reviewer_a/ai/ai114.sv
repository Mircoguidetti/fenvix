module ai114(input logic clk, rst_n, input logic [13:0] a, input logic signed [13:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [2:0] o1, output logic [15:0] o2, output logic [6:0] o3, output logic [7:0] o4);
 logic signed [15:0] s0;
 logic [2:0] s1;
 logic [15:0] s2;
 logic signed [6:0] s3;
 logic signed [7:0] s4;
 always_comb begin s0 = 0; for (int k=0;k<2;k++) begin if (v) s0 ^= $signed(a[k*7 +: 7]) * (b[k*7 +: 7]) + k; end end
 assign s1 = v;
 assign s2 = (((10'(v) + (s1 << 2)) - {2{s0[9:4]}}) > ((v > v ? (b & c[5:3]) : (s0 * s1)) < (v >>> 7) ? j : (|(c) + 10'($unsigned(b)))) ? ((($signed(s0) * c) == ($signed(a) - s1) ? (b <= a ? w : c) : s1) - ((c[6:1] * w) <<< i)) : 16'd4);
 assign s3 = {i, w};
 always_comb begin s4 = '0; for (int k=0;k<8;k++) if (-(((($signed(s2) << i) - {2{i}}) - ({2{s1}} ^ {3{$signed(s2)}}))) > k*3) begin s4 = 8'(k);  end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
