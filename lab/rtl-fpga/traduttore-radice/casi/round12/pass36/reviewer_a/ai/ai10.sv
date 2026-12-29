module ai10(input logic clk, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [12:0] o0, output logic [7:0] o1, output logic [11:0] o2, output logic [0:0] o3, output logic [11:0] o4, output logic [59:0] o5, output logic [2:0] o6, output logic [15:0] o7);
 logic signed [12:0] s0;
 logic [7:0] s1;
 logic [7:0] m1 [16];
 logic [11:0] s2;
 logic signed [0:0] s3;
 logic signed [11:0] s4;
 logic signed [59:0] s5;
 logic l5; wire g5;
 logic signed [2:0] s6;
 logic [15:0] s7;
 logic [15:0] m7 [8];
 assign s0 = ((8'sd7 ^ v) + (c | {c, v}));
 always_ff @(posedge clk) if (w)  begin m1[a[3:0]] <= (8'd5 & (((s0 * i) & s0) - (-(v) * b))); end
 always_ff @(posedge clk) if (v) s1 <= m1[4'(i)];
 always_ff @(posedge clk) begin s2 <= {3{i}}; if (s0) s2 <= s1; end
 always_ff @(negedge clk) case (i[1:0]) 0: s3 <= (s1 ^ 16'd6); 1: s3 <= ((!(!(j)) - s0[7:6]) + (((s1 + a) - b) - {s2, $signed(s0)})); default: s3 <= (24'((!(v) == i ? i : (s0 - w))) > (~(($unsigned(b) | s0)) == ((c > b[33:19] ? s2[11:8] : s1[6:2]) ^ s2[9:3]) ? (!(s2) - {v, s0}) : s1) ? (((s0[9:5] - s0[12:1]) * (w > w ? $signed(s1) : v)) >>> 12) : (8'sd2 | $signed(s2))); endcase
 always_ff @(negedge clk) case (i[1:0]) 0: s4 <= {2{w}}; 1: s4 <= {s2, s3};  endcase
 always_latch if (!clk) l5 = $unsigned(s5); assign g5 = clk & l5; always_ff @(posedge g5) s5 <= v;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s6 <= '0; else if (4'sd0) s6 <= {s0, $signed(s2)}; else s6 <= s6 - (({i, s3} & (v + (s2 <<< j))));
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%36]) m7[3'(j)][k*8 +: 8] <= 8'(((((j > 8'd6 ? ~(i) : v) + s6) * (15'(s7) <<< 12))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s7 <= m7[b[2:0]];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
