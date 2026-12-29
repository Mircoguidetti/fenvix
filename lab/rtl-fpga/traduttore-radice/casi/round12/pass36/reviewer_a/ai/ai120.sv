module ai120(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [23:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [31:0] o3, output logic [0:0] o4, output logic [7:0] o5, output logic [11:0] o6, output logic [19:0] o7);
 logic signed [23:0] s0;
 logic [15:0] s1;
 logic [15:0] m1 [8];
 logic signed [15:0] s2;
 logic [31:0] s3;
 logic [31:0] m3 [8];
 logic [0:0] s4;
 logic [7:0] s5;
 logic [7:0] m5 [4];
 logic [11:0] s6;
 logic signed [19:0] s7;
 always_comb begin s0 = 0; for (int k=0;k<2;k++) begin if (v) s0 += $signed(b[k*12 +: 12]) * $signed(b[k*12 +: 12]) >>> i; end end
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%24]) m1[3'(j)][k*8 +: 8] <= 8'((16'd4) >> (8*k)); end
 always_ff @(posedge clk) if (v) s1 <= m1[b[2:0]];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= '0; else if (^(^({s0, w}))) s2 <= i; else s2 <= s2 + 1;
 always_ff @(posedge clk) if (w)  begin m3[3'(j)] <= (((32'd4 + 16'sd5) * 8'd5) * (4'sd5 > ({s2, w} + (b - i)) ? (8'sd5 * 24'(w)) : ((s3 + w) + (b <= $signed(s1) ? s1 : $unsigned(b))))); end
 assign s3 = m3[b[2:0]];
 assign s4 = $unsigned(s1);
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%24]) m5[a[1:0]][k*8 +: 8] <= 8'((j) >> (8*k)); end
 assign s5 = m5[b[1:0]];
 always_ff @(posedge clk) begin s6 <= 32'd6; if (((16'sd4 >>> 12) * {s4, s3})) s6[5 +: 6] <= {s3, i}; s6[2] <= ((16'sd4 >>> 12) * {s4, s3}); end
 assign s7 = |(s6);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
