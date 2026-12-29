module ai133(input logic clk, rst_n, input logic [20:0] a, input logic signed [20:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [6:0] o1, output logic [15:0] o2, output logic [6:0] o3, output logic [2:0] o4, output logic [15:0] o5, output logic [6:0] o6, output logic [7:0] o7);
 logic [15:0] s0;
 logic [15:0] m0 [4];
 logic signed [6:0] s1;
 logic signed [15:0] s2;
 logic [6:0] s3;
 logic [2:0] s4;
 logic signed [15:0] s5;
 logic signed [6:0] s6;
 logic [7:0] s7;
 logic [7:0] m7 [6];
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%21]) m0[2'(j)][k*8 +: 8] <= 8'(((16'sd0 <<< 7)) >> (8*k)); end
 always_ff @(posedge clk) if (v) s0 <= m0[b[1:0]];
 assign s1 = w;
 always_ff @(posedge clk) begin s2 <= $unsigned(b); if (((&((s0 >= s0 ? w : v)) + &(16'sd0)) < a[9:6] ? (8'd5 <= s1 ? {b[6:4], s1} : (!($signed(c)) - ($signed(s1) + $signed(s0)))) : (8'sd7 >>> i))) s2 <= (14'(4'sd6) - -(32'd7)); end
 always_ff @(negedge clk) case (i[1:0]) 0: s3 <= (8'sd5 | (c & (s1 + (s0 ^ b)))); 1: s3 <= ((((s0 * a) ^ s1) & 10'(($signed(s1) ^ s0))) * v);  endcase
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (8'sd1) s4 <= (((s2[15:9] | 4'd1) + 32'd0) * 4'd7); else s4 <= {s0, c};
 always_comb begin s5 = 0; for (int k=0;k<3;k++) begin if (v) s5 ^= $signed(b[k*7 +: 7]) * $signed(b[k*7 +: 7]) >>> i; end end
 assign s6 = s1;
 always_ff @(posedge clk) if (w) if (32'(a[2:0]) < 6) begin for (int k=0;k<1;k++) if (a[k%21]) m7[a[2:0]][k*8 +: 8] <= 8'(((s5[10:6] + ((8'd3 <= s7[4:3] ? (s1 >= s4 ? $unsigned(s7) : s2[9:9]) : $unsigned(s1)) + (32'd7 < ($signed(s5) & i) ? a : (v - s4))))) >> (8*k)); end
 assign s7 = m7[b[2:0]];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
