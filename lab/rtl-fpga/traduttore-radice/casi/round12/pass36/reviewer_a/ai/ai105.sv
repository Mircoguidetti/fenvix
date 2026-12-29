module ai105(input logic clk, rst_n, input logic [26:0] a, input logic signed [26:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [9:0] o1, output logic [15:0] o2, output logic [2:0] o3);
 logic signed [7:0] s0;
 logic signed [9:0] s1;
 logic [15:0] s2;
 logic [15:0] m2 [8];
 logic [2:0] s3;
 always_comb begin s0 = '0; for (int k=0;k<8;k++) if ((((c * i) > {j, i} ? !(8'd4) : $unsigned(c)) - (((w <<< 9) == (w * a[20:11]) ? (a[25:12] <= $signed(j) ? b : $signed(c)) : ($signed(j) + v)) | 8'd6)) > k*3) begin s0 = 8'(k);  end end
 assign s1 = c;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%27]) m2[3'(j)][k*8 +: 8] <= 8'((-(({2{$signed(s2)}} <= ^({s1, $signed(s0)}) ? ({2{s2}} + (v << 2)) : (s0 - 16'sd4)))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s2 <= m2[3'(i)];
 assign s3 = {2{s1}};
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
