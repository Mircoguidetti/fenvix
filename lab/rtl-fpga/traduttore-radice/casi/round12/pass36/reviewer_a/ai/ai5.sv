module ai5(input logic clk, rst_n, input logic [31:0] a, input logic signed [31:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [7:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [31:0] o4, output logic [15:0] o5, output logic [8:0] o6, output logic [2:0] o7);
 logic signed [7:0] s0;
 logic [7:0] s1;
 logic l1; wire g1;
 logic signed [39:0] s2;
 logic [39:0] s3;
 logic [31:0] s4;
 logic [31:0] m4 [8];
 logic signed [15:0] s5;
 logic [8:0] s6;
 logic [2:0] s7;
 assign s0 = (11'(b) - ^(((b * w) - j)));
 always_latch if (!clk) l1 = j; assign g1 = clk & l1; always_ff @(posedge g1) s1 <= i;
 assign s2 = !(i);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if (s2) s3 <= c; else s3 <= ({s2, $signed(s0)} - ({s0[4:1], $signed(s0)} + 4'd6));
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<4;k++) if (a[k%32]) m4[3'(j)][k*8 +: 8] <= 8'((16'((((i ^ b) - s4[29:29]) ^ 4'd5))) >> (8*k)); end
 assign s4 = m4[3'(i)];
 always_comb begin s5 = 0; for (int k=0;k<4;k++) begin if (1) s5 -= $signed(a[k*8 +: 8]) * $signed(a[k*8 +: 8]) + k; end end
 assign s6 = {3{b}};
 always_ff @(posedge clk) case (i[1:0]) 0: s7 <= (s6 - ($unsigned(s4) + s6)); 1: s7 <= s6;  endcase
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
