module ai106(input logic clk, rst_n, input logic [11:0] a, input logic signed [11:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [3:0] o1, output logic [0:0] o2, output logic [31:0] o3, output logic [0:0] o4, output logic [7:0] o5, output logic [15:0] o6, output logic [4:0] o7);
 logic signed [7:0] s0;
 logic [3:0] s1;
 logic signed [0:0] s2;
 logic [31:0] s3;
 logic [31:0] m3 [6];
 logic signed [0:0] s4;
 logic [7:0] s5;
 logic [7:0] m5 [4];
 logic signed [15:0] s6;
 logic signed [4:0] s7;
 logic l7; wire g7;
 always_comb begin s0 = '0; for (int k=0;k<8;k++) if ({$unsigned(a), $signed(c)} > k*3) begin s0 = 8'(k);  end end
 always_ff @(negedge clk) case (i[1:0]) 0: s1 <= ((((s0[3:1] <= b ? c : b[(i%3)*4 +: 4]) >>> j) << 4) * (32'd3 * ^(i))); 1: s1 <= (({3{$unsigned(j)}} ^ ((w * w) * a[(i%3)*4 +: 4])) * (((s0 != a ? w : j) > (j[1:1] << 4) ? s0 : $signed(j)) | {3{i}}));  endcase
 assign s2 = {2{j}};
 always_ff @(posedge clk) if (w) if (32'(a[2:0]) < 6) begin for (int k=0;k<4;k++) if (a[k%12]) m3[a[2:0]][k*8 +: 8] <= 8'((({3{i}} ^ (((v * s3) + 4'd3) ^ (4'd2 <= s1[2:1] ? (s0 - s1[3:1]) : s2)))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s3 <= m3[3'(i)];
 assign s4 = 16'd0;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%12]) m5[2'(j)][k*8 +: 8] <= 8'(({3{s4}}) >> (8*k)); end
 always_ff @(posedge clk) if (v) s5 <= m5[2'(i)];
 always_comb begin s6 = 0; for (int k=0;k<3;k++) begin if (1) s6 += $signed(a[k*4 +: 4]) * (b[k*4 +: 4]) + k; end end
 always_latch if (!clk) l7 = s5; assign g7 = clk & l7; always_ff @(posedge g7) s7 <= {2{s6}};
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
