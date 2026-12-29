module ai193(input logic clk, rst_n, input logic [13:0] a, input logic signed [13:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [6:0] o0, output logic [15:0] o1, output logic [0:0] o2, output logic [19:0] o3, output logic [7:0] o4, output logic [6:0] o5, output logic [0:0] o6, output logic [6:0] o7);
 logic signed [6:0] s0;
 logic [15:0] s1;
 logic [15:0] m1 [4];
 logic signed [0:0] s2;
 logic signed [19:0] s3;
 logic l3; wire g3;
 logic [7:0] s4;
 logic [6:0] s5;
 logic [0:0] s6;
 logic [6:0] s7;
 assign s0 = 7'((10'((j >> 7)) * ((w >> j) | (w != a[13:8] ? $unsigned(j) : c))));
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%14]) m1[a[1:0]][k*8 +: 8] <= 8'((((((s0 - s1) - (v >= $signed(s1) ? v : a[8:6])) > ((i + b) + ($signed(s0) >> i)) ? v : (s0 - ($signed(a) | $signed(s1)))) <<< j)) >> (8*k)); end
 always_ff @(posedge clk) if (v) s1 <= m1[2'(i)];
 assign s2 = $signed(s1);
 always_latch if (!clk) l3 = c; assign g3 = clk & l3; always_ff @(posedge g3) s3 <= (8'd5 | w);
 always_comb begin s4 = '0; for (int k=0;k<8;k++) if ({2{v}} > k*3) begin s4 = 8'(k);  end end
 assign s5 = 10'(14'(-((s3[12:5] >>> 2))));
 assign s6 = b[(i%2)*7 +: 7];
 assign s7 = ((($unsigned(s4) << 2) * (($signed(s4) < $signed(s4) ? s4[5:4] : i) | {3{s1}})) & (8'sd4 <<< 7));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
