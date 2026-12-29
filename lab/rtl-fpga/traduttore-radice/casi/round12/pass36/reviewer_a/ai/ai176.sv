module ai176(input logic clk, ck2, rst_n, input logic [7:0] a, input logic signed [7:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [7:0] o1, output logic [3:0] o2, output logic [0:0] o3, output logic [3:0] o4, output logic [3:0] o5, output logic [15:0] o6);
 logic signed [15:0] s0;
 logic signed [7:0] s1;
 logic [3:0] s2;
 logic signed [0:0] s3;
 logic [3:0] s4;
 logic [3:0] s5;
 logic signed [15:0] s6;
 always_comb begin s0 = 0; for (int k=0;k<2;k++) begin if (1) s0 -= $signed(a[k*4 +: 4]) * $signed(a[k*4 +: 4]); end end
 always_comb begin s1 = '0; for (int k=0;k<8;k++) if (({3{s0}} ^ (8'({2{c}}) & {w, a})) > k*3) begin s1 = 8'(k);  end end
 always_ff @(posedge clk) case (i[1:0]) 0: s2 <= (j + s0); 1: s2 <= $signed(s1); default: s2 <= (((a[2:2] & |($unsigned(j))) > ((s0 - s1) | b) ? (8'(a[6:5]) - 8'sd4) : ((w + s1) * s1)) ^ -(4'd5)); endcase
 always_ff @(posedge ck2) begin s3 <= 8'(s2); if (({i, s0} >= i ? 8'd1 : s0[15:11])) s3 <= (4'd2 - s1); end
 assign s4 = -(a);
 assign s5 = {2{s2}};
 always_comb begin s6 = 0; for (int k=0;k<2;k++) begin if (1) s6 += $signed(a[k*4 +: 4]) * $signed(a[k*4 +: 4]); end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
