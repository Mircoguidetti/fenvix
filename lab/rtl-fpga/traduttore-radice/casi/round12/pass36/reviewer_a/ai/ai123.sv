module ai123(input logic clk, ck2, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [19:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [8:0] o3, output logic [7:0] o4, output logic [7:0] o5);
 logic signed [19:0] s0;
 logic signed [15:0] s1;
 logic [15:0] s2;
 logic l2; wire g2;
 logic signed [8:0] s3;
 logic [7:0] s4;
 logic [7:0] s5;
 logic [7:0] m5 [8];
 assign s0 = 8'((((b ^ b) + (i <= $unsigned(a) ? b : $unsigned(c))) - 4'd5));
 always_comb begin s1 = 0; for (int k=0;k<2;k++) begin if (1) s1 -= $signed(a[k*8 +: 8]) * $signed(a[k*8 +: 8]) >>> i; end end
 always_latch if (!ck2) l2 = s1; assign g2 = ck2 & l2; always_ff @(posedge g2) s2 <= ((((s0 >= $signed(a) ? $unsigned(b) : c) * (s0 ^ s0)) ^ v) <<< i);
 always_ff @(posedge clk) case (i[1:0]) 0: s3 <= s1; 1: s3 <= (c < 16'd6 ? (s2 << i) : a[(i%2)*8 +: 8]);  endcase
 assign s4 = s1;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%16]) m5[a[2:0]][k*8 +: 8] <= 8'((s3) >> (8*k)); end
 assign s5 = m5[3'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
