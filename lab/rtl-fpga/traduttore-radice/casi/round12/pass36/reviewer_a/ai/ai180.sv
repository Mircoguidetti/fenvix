module ai180(input logic clk, ck2, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [4:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [31:0] o3, output logic [3:0] o4, output logic [15:0] o5, output logic [2:0] o6, output logic [4:0] o7);
 logic signed [4:0] s0;
 logic signed [7:0] s1;
 logic [7:0] s2;
 logic [7:0] m2 [16];
 logic [31:0] s3;
 logic [31:0] m3 [16];
 logic signed [3:0] s4;
 logic [15:0] s5;
 logic [15:0] m5 [6];
 logic [2:0] s6;
 logic signed [4:0] s7;
 assign s0 = (((a[5:2] - ^(v)) - 4'sd0) + (32'd4 - w));
 always_comb begin s1 = '0; for (int k=0;k<8;k++) if (({2{a}} + 8'({3{j}})) > k*3) begin s1 = 8'(k);  end end
 always_ff @(posedge ck2) if (w)  begin for (int k=0;k<1;k++) if (a[k%16]) m2[a[3:0]][k*8 +: 8] <= 8'((4'd7) >> (8*k)); end
 always_ff @(posedge ck2) if (v) s2 <= m2[b[3:0]];
 always_ff @(posedge ck2) if (w)  begin m3[4'(j)] <= s3; end
 assign s3 = m3[4'(i)];
 assign s4 = ~(((32'd4 * ($signed(s1) & j)) - ((w ^ i) | 16'd0)));
 always_ff @(posedge clk) if (w) if (32'(a[2:0]) < 6) begin for (int k=0;k<2;k++) if (a[k%16]) m5[a[2:0]][k*8 +: 8] <= 8'(($signed(s2)) >> (8*k)); end
 always_ff @(posedge clk) if (v) s5 <= m5[3'(i)];
 assign s6 = $signed(s4);
 always_ff @(negedge clk) case (i[1:0]) 0: s7 <= (((s6 >= (s4 >= w ? a : s6) ? ($signed(s5) + c) : -(s1)) ^ b) + s5); 1: s7 <= (s1[6:1] << i);  endcase
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
