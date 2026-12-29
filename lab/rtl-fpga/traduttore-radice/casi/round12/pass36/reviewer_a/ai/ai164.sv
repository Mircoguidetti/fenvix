module ai164(input logic clk, ck2, rst_n, input logic [20:0] a, input logic signed [20:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [2:0] o0, output logic [15:0] o1, output logic [7:0] o2, output logic [31:0] o3, output logic [31:0] o4, output logic [0:0] o5, output logic [13:0] o6);
 logic [2:0] s0;
 logic signed [15:0] s1;
 logic signed [7:0] s2;
 logic [31:0] s3;
 logic [31:0] m3 [6];
 logic [31:0] s4;
 logic [31:0] m4 [4];
 logic signed [0:0] s5;
 logic [13:0] s6;
 always_ff @(negedge clk) case (i[1:0]) 0: s0 <= (i & c); 1: s0 <= i; default: s0 <= w; endcase
 always_comb begin s1 = 0; for (int k=0;k<3;k++) begin if (1) s1 ^= $signed(a[k*7 +: 7]) * (b[k*7 +: 7]); end end
 always_comb begin s2 = '0; for (int k=0;k<8;k++) if ((i & (!((a[(i%3)*7 +: 7] >> 7)) << i)) > k*3) begin s2 = 8'(k);  end end
 always_ff @(posedge clk) if (w) if (32'(a[2:0]) < 6) begin for (int k=0;k<4;k++) if (a[k%21]) m3[a[2:0]][k*8 +: 8] <= 8'(((w - ({s1, s0} ^ {3{$signed(a)}}))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s3 <= m3[3'(i)];
 always_ff @(posedge ck2) if (w)  begin for (int k=0;k<4;k++) if (a[k%21]) m4[2'(j)][k*8 +: 8] <= 8'((s0) >> (8*k)); end
 always_ff @(posedge ck2) if (v) s4 <= m4[b[1:0]];
 always_ff @(negedge clk) case (i[1:0]) 0: s5 <= ({s1, v} * 14'(32'd5)); 1: s5 <= ((((s0 >> 7) + (j ^ $signed(j))) - ((s0 == $signed(s3) ? s0 : $signed(s1)) + (b[(i%3)*7 +: 7] | a))) * (4'd5 == 4'sd1 ? ~(16'd7) : 7'((s4 & i))));  endcase
 assign s6 = {3{s3}};
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
