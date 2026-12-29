module ai186(input logic clk, rst_n, input logic [26:0] a, input logic signed [26:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [17:0] o1, output logic [15:0] o2, output logic [8:0] o3, output logic [0:0] o4, output logic [0:0] o5, output logic [19:0] o6);
 logic [7:0] s0;
 logic [17:0] s1;
 logic [15:0] s2;
 logic [15:0] m2 [6];
 logic signed [8:0] s3;
 logic signed [0:0] s4;
 logic signed [0:0] s5;
 logic [19:0] s6;
 always_comb begin s0 = '0; for (int k=0;k<8;k++) if ((a ^ ((i - w) * {2{$unsigned(c)}})) > k*3) begin s0 = 8'(k);  end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if (w) s1 <= (4'sd4 >>> j); else s1 <= s1 - (w);
 always_ff @(posedge clk) if (w) if (32'(3'(j)) < 6) begin for (int k=0;k<2;k++) if (a[k%27]) m2[3'(j)][k*8 +: 8] <= 8'(((((w | 16'd2) * w) ^ s0[3:1])) >> (8*k)); end
 always_ff @(posedge clk) if (v) s2 <= m2[3'(i)];
 assign s3 = s1[6:4];
 assign s4 = s0;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s5 <= '0; else if (&(&(s0))) s5 <= (12'((s4 < 32'd6 ? c : ($signed(s3) + s4))) & $signed(s3)); else s5 <= s5 - (&(s3));
 assign s6 = s0;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
