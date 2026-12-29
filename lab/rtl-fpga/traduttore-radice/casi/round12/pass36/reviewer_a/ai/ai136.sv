module ai136(input logic clk, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [4:0] o0, output logic [31:0] o1, output logic [19:0] o2, output logic [3:0] o3, output logic [15:0] o4, output logic [3:0] o5, output logic [15:0] o6);
 logic signed [4:0] s0;
 logic [31:0] s1;
 logic [31:0] m1 [6];
 logic signed [19:0] s2;
 logic l2; wire g2;
 logic signed [3:0] s3;
 logic [15:0] s4;
 logic [15:0] m4 [16];
 logic signed [3:0] s5;
 logic signed [15:0] s6;
 always_ff @(posedge clk) case (i[1:0]) 0: s0 <= v; 1: s0 <= (a[(i%4)*4 +: 4] >>> j); default: s0 <= $signed(j); endcase
 always_ff @(posedge clk) if (w) if (32'(3'(j)) < 6) begin for (int k=0;k<4;k++) if (a[k%16]) m1[3'(j)][k*8 +: 8] <= 8'((v) >> (8*k)); end
 always_ff @(posedge clk) if (v) s1 <= m1[3'(i)];
 always_latch if (!clk) l2 = c; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= (({j[1:1], $signed(s1)} == $signed(s1) ? 16'sd0 : 8'((v + s0))) >> 4);
 always_ff @(posedge clk) case (i[1:0]) 0: s3 <= (-((8'(w) * (v + s0[3:2]))) - a[9:7]); 1: s3 <= {3{$unsigned(s2)}};  endcase
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%16]) m4[a[3:0]][k*8 +: 8] <= 8'((16'd3) >> (8*k)); end
 always_ff @(posedge clk) if (v) s4 <= m4[b[3:0]];
 assign s5 = j[3:2];
 always_comb begin s6 = 0; for (int k=0;k<4;k++) begin if (v) s6 ^= $signed(a[k*4 +: 4]) * $signed(b[k*4 +: 4]) >>> i; end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
