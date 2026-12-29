module ai108(input logic clk, ck2, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [19:0] o1, output logic [19:0] o2, output logic [7:0] o3, output logic [31:0] o4, output logic [19:0] o5, output logic [0:0] o6);
 logic [15:0] s0;
 logic [15:0] m0 [8];
 logic signed [19:0] s1;
 logic l1; wire g1;
 logic [19:0] s2;
 logic l2; wire g2;
 logic [7:0] s3;
 logic [7:0] m3 [6];
 logic [31:0] s4;
 logic [31:0] m4 [8];
 logic [19:0] s5;
 logic signed [0:0] s6;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%24]) m0[3'(j)][k*8 +: 8] <= 8'((i) >> (8*k)); end
 always_ff @(posedge clk) if (v) s0 <= m0[b[2:0]];
 always_latch if (!clk) l1 = b; assign g1 = clk & l1; always_ff @(posedge g1) s1 <= 12'(((-(a[(i%2)*12 +: 12]) <<< i) ^ {v, i}));
 always_latch if (!clk) l2 = v; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= ~({2{v}});
 always_ff @(posedge ck2) if (w) if (32'(3'(j)) < 6) begin for (int k=0;k<1;k++) if (a[k%24]) m3[3'(j)][k*8 +: 8] <= 8'((32'd3) >> (8*k)); end
 always_ff @(posedge ck2) if (v) s3 <= m3[3'(i)];
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<4;k++) if (a[k%24]) m4[3'(j)][k*8 +: 8] <= 8'((4'd2) >> (8*k)); end
 always_ff @(posedge clk) if (v) s4 <= m4[b[2:0]];
 always_ff @(posedge ck2) begin s5 <= (((32'sd6 - v) != ((s3 + c[10:2]) + $signed(s4)) ? {$signed(s4), s2} : {3{$signed(s3)}}) == ({s1, s3} <<< i) ? ({2{c[8:7]}} - ((i + v) - (i <<< i))) : {2{$signed(s0)}}); if (!(&(((s0 == $signed(s1) ? $unsigned(b) : s0) + (v * a[19:13]))))) s5 <= c; end
 always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) s6 <= '0; else if ((16'd4 - {w, s0})) s6 <= {3{$unsigned(s3)}}; else s6 <= ($unsigned(s2) < (({$signed(s5), $signed(s2)} - (a + s4)) & ($signed(s2) * (i << 12))) ? 32'd7 : ((&($signed(s5)) == $unsigned(c) ? (j[4:1] ^ $signed(c)) : 8'd4) << 2));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
