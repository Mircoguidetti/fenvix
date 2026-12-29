module ai119(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [23:0] o0, output logic [23:0] o1, output logic [2:0] o2, output logic [7:0] o3, output logic [0:0] o4, output logic [11:0] o5, output logic [2:0] o6, output logic [12:0] o7);
 logic signed [23:0] s0;
 logic signed [23:0] s1;
 logic [2:0] s2;
 logic [7:0] s3;
 logic [7:0] m3 [8];
 logic signed [0:0] s4;
 logic [11:0] s5;
 logic [2:0] s6;
 logic [12:0] s7;
 always_comb begin s0 = 0; for (int k=0;k<2;k++) begin if (1) s0 += $signed(a[k*12 +: 12]) * $signed(a[k*12 +: 12]) >>> i; end end
 always_comb begin s1 = 0; for (int k=0;k<2;k++) begin if (1) s1 -= $signed(a[k*12 +: 12]) * $unsigned(b[k*12 +: 12]); end end
 always_ff @(negedge clk) case (i[1:0]) 0: s2 <= $signed(j); 1: s2 <= (s1 > ({s1, $unsigned(s0)} - i) ? ((15'(b) - {2{v}}) ^ ((i & c) * ($signed(s0) >>> i))) : 4'd2); default: s2 <= ((s1 + ($unsigned(s0) >> 2)) * s1); endcase
 always_ff @(posedge clk) if (w)  begin m3[3'(j)] <= i; end
 always_ff @(posedge clk) if (v) s3 <= m3[3'(i)];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (((&(a) <<< 2) - (w ^ s3))) s4 <= (((8'd0 >> j) - 4'sd7) + $signed(s0)); else s4 <= s4 - ((16'sd5 + (16'd0 + {a[(i%2)*12 +: 12], $signed(s0)})));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s5 <= '0; else if ((({c, s4} < $signed(s0) ? ((s4 <= a[20:16] ? s0 : c[1:0]) ^ (w - v)) : 12'(($unsigned(s0) < s3[2:1] ? s4 : $unsigned(s1)))) - (s2 * 16'd3))) s5 <= (s4 - c[11:7]); else s5 <= s5 - ((!(|(($unsigned(s0) - s4))) <<< i));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s6 <= '0; else if (s3) s6 <= ((((b * s1) + {a[22:15], s0}) != (!($signed(b)) * ($unsigned(s0) << 12)) ? s3 : (($unsigned(s1) >= s3 ? v : s0) + 12'(s1))) > 8'sd7 ? (((i * i) + (s1 + s4)) + (($unsigned(s1) >>> 12) * 24'(b[23:9]))) : (((j - b[(i%2)*12 +: 12]) - (c & s5)) > 4'sd3 ? {s3[7:0], s2} : ((c + s5) << 2))); else s6 <= (((($unsigned(s3) ^ i) * 12'(b)) <= (($unsigned(s1) >>> j) * ($signed(s0) * a[23:18])) ? v : s0) >>> i);
 assign s7 = ((24'(24'($signed(s1))) - ((s3 - j[1:0]) == $signed(s0) ? (s2 >= s4 ? s1 : v) : (s0 + b))) * (&((s2 ^ b)) - ({3{v}} | s2)));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
