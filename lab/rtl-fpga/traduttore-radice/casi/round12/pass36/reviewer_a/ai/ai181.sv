module ai181(input logic clk, rst_n, input logic [7:0] a, input logic signed [7:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [3:0] o3, output logic [7:0] o4, output logic [19:0] o5);
 logic signed [7:0] s0;
 logic [15:0] s1;
 logic signed [15:0] s2;
 logic [3:0] s3;
 logic l3; wire g3;
 logic signed [7:0] s4;
 logic signed [19:0] s5;
 always_comb begin s0 = '0; for (int k=0;k<8;k++) if ({w, c} > k*3) begin s0 = 8'(k);  end end
 assign s1 = 4'(8'((32'd6 | {2{$signed(s0)}})));
 always_comb begin s2 = 0; for (int k=0;k<2;k++) begin if (1) s2 += $signed(a[k*4 +: 4]) * (b[k*4 +: 4]); end end
 always_latch if (!clk) l3 = s2; assign g3 = clk & l3; always_ff @(posedge g3) s3 <= (((!(s2[8:1]) == (j + j[2:1]) ? ~(w) : ($signed(s0) ^ v)) >> i) - s0);
 assign s4 = $signed(s1);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s5 <= '0; else if ((c <<< i)) s5 <= ({2{s4[4:3]}} == s2[9:2] ? 4'($unsigned(s3)) : 32'sd3); else s5 <= s2;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
