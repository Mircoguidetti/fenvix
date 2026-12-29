module ai111(input logic clk, rst_n, input logic [13:0] a, input logic signed [13:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [2:0] o0, output logic [0:0] o1, output logic [6:0] o2, output logic [31:0] o3, output logic [13:0] o4, output logic [13:0] o5, output logic [13:0] o6);
 logic signed [2:0] s0;
 logic signed [0:0] s1;
 logic l1; wire g1;
 logic [6:0] s2;
 logic [31:0] s3;
 logic [31:0] m3 [6];
 logic [13:0] s4;
 logic signed [13:0] s5;
 logic signed [13:0] s6;
 assign s0 = ({v, i} * ((($signed(b) ^ a) & ^(w)) >>> 2));
 always_latch if (!clk) l1 = i; assign g1 = clk & l1; always_ff @(posedge g1) s1 <= (&(7'((s0 != s0 ? s0 : $unsigned(c)))) + s0);
 assign s2 = 10'((((s0 >> j) * (v + s1)) == w ? ((s0 * i) <= 4'd2 ? b[(i%2)*7 +: 7] : (i & s0)) : v));
 always_ff @(posedge clk) if (w) if (32'(a[2:0]) < 6) begin for (int k=0;k<4;k++) if (a[k%14]) m3[a[2:0]][k*8 +: 8] <= 8'(((8'd5 + $signed(s2))) >> (8*k)); end
 assign s3 = m3[3'(i)];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (~(((4'd0 <<< 2) + 16'sd0))) s4 <= ({s0, s0} >>> 2); else s4 <= s4 - (8'sd5);
 always_ff @(posedge clk) begin s5 <= 8'd7; if (~((s1 * ((s3 != s1 ? s0 : s1) & 32'sd7)))) s5 <= $signed(j); end
 assign s6 = |((((s0 & s1) > (s3[25:9] * a) ? 4'sd1 : !(b)) - ((s2 <<< 7) + v)));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
