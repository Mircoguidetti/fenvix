module ai107(input logic clk, rst_n, input logic [47:0] a, input logic signed [47:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [12:0] o0, output logic [23:0] o1, output logic [23:0] o2, output logic [23:0] o3, output logic [23:0] o4, output logic [2:0] o5, output logic [11:0] o6);
 logic signed [12:0] s0;
 logic [23:0] s1;
 logic signed [23:0] s2;
 logic l2; wire g2;
 logic signed [23:0] s3;
 logic signed [23:0] s4;
 logic signed [2:0] s5;
 logic [11:0] s6;
 logic l6; wire g6;
 always_ff @(posedge clk) case (i[1:0]) 0: s0 <= ($signed(j) | 4'd5); 1: s0 <= j;  endcase
 assign s1 = (j & j);
 always_latch if (!clk) l2 = i; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= w;
 always_comb begin s3 = 0; for (int k=0;k<4;k++) begin if (1) s3 ^= $signed(b[k*12 +: 12]) * (b[k*12 +: 12]); end end
 always_comb begin s4 = 0; for (int k=0;k<4;k++) begin if (v) s4 ^= $signed(b[k*12 +: 12]) * (b[k*12 +: 12]) >>> i; end end
 always_ff @(posedge clk) case (i[1:0]) 0: s5 <= ((((i ^ a) * |(s0[11:10])) * ^(24'($signed(s2)))) + {3{c}}); 1: s5 <= $unsigned(j);  endcase
 always_latch if (!clk) l6 = v; assign g6 = clk & l6; always_ff @(posedge g6) s6 <= (15'(s4) | $unsigned(s1));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
