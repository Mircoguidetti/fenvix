module ai131(input logic clk, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [3:0] o0, output logic [15:0] o1, output logic [2:0] o2, output logic [3:0] o3, output logic [15:0] o4, output logic [3:0] o5, output logic [19:0] o6);
 logic signed [3:0] s0;
 logic [15:0] s1;
 logic [15:0] m1 [4];
 logic signed [2:0] s2;
 logic signed [3:0] s3;
 logic [15:0] s4;
 logic [15:0] m4 [8];
 logic [3:0] s5;
 logic [19:0] s6;
 assign s0 = (|(({2{b[15:8]}} - (j > v ? v : a))) - 4'sd1);
 always_ff @(posedge clk) if (w)  begin m1[a[1:0]] <= {3{v}}; end
 always_ff @(posedge clk) if (v) s1 <= m1[2'(i)];
 assign s2 = c;
 always_ff @(posedge clk) case (i[1:0]) 0: s3 <= {s0, $signed(s1)}; 1: s3 <= $unsigned(c);  endcase
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%16]) m4[a[2:0]][k*8 +: 8] <= 8'(((((v > j ? {$signed(s0), s4[10:7]} : ($signed(c) >>> 4)) >> i) + 8'sd4)) >> (8*k)); end
 assign s4 = m4[b[2:0]];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s5 <= '0; else if (j) s5 <= (j == ((s1 >= $signed(s1) ? c : (b >= s0[0:0] ? j[4:0] : j)) - ((s4 << j) + (j * $unsigned(s4)))) ? {3{$signed(s1)}} : ((^(w) - (s0 != w ? $signed(s0) : s4)) >>> 2)); else s5 <= s5 + 1;
 always_ff @(posedge clk) begin s6 <= {3{s4}}; if ((s2 * (((s3 * v) & 16'd5) <<< i))) s6 <= 16'd0; end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
