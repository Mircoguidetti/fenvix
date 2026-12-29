module ai184(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [11:0] o0, output logic [11:0] o1, output logic [23:0] o2, output logic [7:0] o3, output logic [15:0] o4, output logic [23:0] o5);
 logic signed [11:0] s0;
 logic [11:0] s1;
 logic signed [23:0] s2;
 logic signed [7:0] s3;
 logic [15:0] s4;
 logic [15:0] m4 [16];
 logic signed [23:0] s5;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if (j) s0 <= {w, j}; else s0 <= s0 - (i);
 always_ff @(posedge clk) begin s1 <= (15'(v) << 12); if (12'(4'sd4)) s1 <= (j ^ ({v, w} != &((i * i)) ? ({3{i}} + w) : ((s0 + s0) ^ (a[12:9] < s0[8:7] ? b : $unsigned(c))))); end
 always_comb begin s2 = 0; for (int k=0;k<2;k++) begin if (v) s2 -= $signed(a[k*12 +: 12]) * $unsigned(b[k*12 +: 12]) >>> i; end end
 always_comb begin s3 = '0; for (int k=0;k<8;k++) if (($signed(a) < (j + {v, s1}) ? (s0[6:6] << i) : (({$signed(s2), i} >>> i) & 24'({3{b[(i%2)*12 +: 12]}}))) > k*3) begin s3 = 8'(k);  end end
 always_ff @(posedge clk) if (w)  begin m4[a[3:0]] <= s1; end
 always_ff @(posedge clk) if (v) s4 <= m4[b[3:0]];
 assign s5 = ((s2 | 32'd1) <<< j);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
