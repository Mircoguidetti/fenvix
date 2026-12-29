module ai182(input logic clk, rst_n, input logic [9:0] a, input logic signed [9:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [4:0] o0, output logic [2:0] o1, output logic [19:0] o2, output logic [2:0] o3, output logic [9:0] o4, output logic [15:0] o5);
 logic [4:0] s0;
 logic [2:0] s1;
 logic signed [19:0] s2;
 logic [2:0] s3;
 logic l3; wire g3;
 logic signed [9:0] s4;
 logic signed [15:0] s5;
 always_ff @(posedge clk) case (i[1:0]) 0: s0 <= 16'sd7; 1: s0 <= (4'sd5 >>> i); default: s0 <= v; endcase
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if (a) s1 <= (((&(w) & 10'(w)) + ((i + w) - i)) <<< j); else s1 <= i;
 assign s2 = v;
 always_latch if (!clk) l3 = j[2:2]; assign g3 = clk & l3; always_ff @(posedge g3) s3 <= ((((a[(i%2)*5 +: 5] <<< i) << j) << j) | (((a << j) - (b << i)) - (8'(s1) + (s0 <= b[(i%2)*5 +: 5] ? s2 : a[(i%2)*5 +: 5]))));
 assign s4 = c;
 always_comb begin s5 = 0; for (int k=0;k<2;k++) begin if (1) s5 ^= $signed(a[k*5 +: 5]) * $signed(b[k*5 +: 5]) + k; end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
