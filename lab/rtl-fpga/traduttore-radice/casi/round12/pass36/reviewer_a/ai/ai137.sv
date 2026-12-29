module ai137(input logic clk, ck2, rst_n, input logic [20:0] a, input logic signed [20:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [19:0] o0, output logic [15:0] o1, output logic [7:0] o2, output logic [19:0] o3, output logic [6:0] o4);
 logic [19:0] s0;
 logic [15:0] s1;
 logic [15:0] m1 [4];
 logic [7:0] s2;
 logic signed [19:0] s3;
 logic signed [6:0] s4;
 assign s0 = ({w, i} * ({3{a[19:4]}} ^ w));
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%21]) m1[a[1:0]][k*8 +: 8] <= 8'((v) >> (8*k)); end
 always_ff @(posedge clk) if (v) s1 <= m1[b[1:0]];
 always_comb begin s2 = '0; for (int k=0;k<8;k++) if ((((s0 == (i >> j) ? 14'(w) : 16'd7) * (($signed(s0) >= $unsigned(s1) ? w : c) << j)) - |(((c[6:1] + w) < (w ^ v) ? 7'(v) : (v >= i ? s0 : $signed(c))))) > k*3) begin s2 = 8'(k); break; end end
 always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) s3 <= '0; else if ((8'sd7 * (((s2 << j) == 7'(s0) ? s2 : (b[(i%3)*7 +: 7] - s0)) + w))) s3 <= ((((w > i ? s2 : j) << 7) <= ((s0 + v) | (s0 - b)) ? i : {$signed(s0), b}) | i); else s3 <= s3 + 1;
 always_ff @(negedge ck2) case (i[1:0]) 0: s4 <= {3{b}}; 1: s4 <= ({3{$signed(s1)}} + ((a[(i%3)*7 +: 7] - {s1, $unsigned(s0)}) - v));  endcase
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
