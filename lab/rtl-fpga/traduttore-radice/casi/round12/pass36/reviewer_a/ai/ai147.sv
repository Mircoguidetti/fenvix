module ai147(input logic clk, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [31:0] o1, output logic [15:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [15:0] o5, output logic [7:0] o6);
 logic signed [15:0] s0;
 logic [31:0] s1;
 logic [31:0] m1 [4];
 logic signed [15:0] s2;
 logic [7:0] s3;
 logic signed [7:0] s4;
 logic [15:0] s5;
 logic signed [7:0] s6;
 always_comb begin s0 = 0; for (int k=0;k<2;k++) begin if (1) s0 ^= $signed(a[k*8 +: 8]) * $unsigned(b[k*8 +: 8]) >>> i; end end
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<4;k++) if (a[k%16]) m1[a[1:0]][k*8 +: 8] <= 8'((w) >> (8*k)); end
 assign s1 = m1[b[1:0]];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= '0; else if ($signed(j)) s2 <= {2{a[15:12]}}; else s2 <= 11'(i);
 assign s3 = (b | (s2 ^ ($signed(s1) - {v, i})));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (s0) s4 <= {3{s0}}; else s4 <= s4 - (s2[15:12]);
 assign s5 = 11'((16'sd6 - v));
 always_ff @(posedge clk) begin s6 <= ((8'((s0 < s3[6:4] ? s5[15:8] : s0)) - {3{$signed(s5)}}) != ({2{w}} + ((s3 >= w ? c[6:2] : s5) + (j << 8))) ? ((|(s3) + {2{$signed(c)}}) + {s1, s0}) : 16'd6); if (32'd7) s6 <= 11'((16'(32'd2) - (($unsigned(b) - $signed(s0)) != ($unsigned(s3) >>> 2) ? (s5 + s0) : s5[14:12]))); end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
