module ai9(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [2:0] o1, output logic [0:0] o2, output logic [2:0] o3, output logic [7:0] o4);
 logic signed [7:0] s0;
 logic [2:0] s1;
 logic [0:0] s2;
 logic signed [2:0] s3;
 logic [7:0] s4;
 logic [7:0] m4 [16];
 assign s0 = (((($signed(j) + i) + b) * (11'(v) - 8'(v))) >>> 2);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if (i) s1 <= $signed(a); else s1 <= s1 - (w);
 assign s2 = |(b);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if (~(&((i + (a & j))))) s3 <= (b - (s2 < s1 ? !(4'sd6) : {2{c[5:0]}})); else s3 <= s3 - ({s1, s2});
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%24]) m4[a[3:0]][k*8 +: 8] <= 8'(((((s0 + (s4 | s1)) > 8'sd2 ? b : (4'd4 > ($signed(c) | c) ? s0[6:1] : (s3 < j ? c : a))) - (((s3 | a[21:18]) * ($signed(c) * $signed(c))) * s3))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s4 <= m4[b[3:0]];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
