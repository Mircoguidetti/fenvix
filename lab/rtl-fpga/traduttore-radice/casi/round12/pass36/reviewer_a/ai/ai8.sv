module ai8(input logic clk, ck2, rst_n, input logic [20:0] a, input logic signed [20:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [0:0] o1, output logic [15:0] o2, output logic [13:0] o3, output logic [7:0] o4);
 logic [7:0] s0;
 logic [7:0] m0 [8];
 logic signed [0:0] s1;
 logic l1; wire g1;
 logic [15:0] s2;
 logic [15:0] m2 [6];
 logic [13:0] s3;
 logic signed [7:0] s4;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%21]) m0[3'(j)][k*8 +: 8] <= 8'(((s0 - (^(i) | ((b[5:3] + w) + ($unsigned(s0) * c[4:4]))))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s0 <= m0[3'(i)];
 always_latch if (!clk) l1 = j; assign g1 = clk & l1; always_ff @(posedge g1) s1 <= ((((w - v) - (c | $signed(b))) * 10'(i)) | (32'd6 | {w, w}));
 always_ff @(posedge ck2) if (w) if (32'(3'(j)) < 6) begin m2[3'(j)] <= 7'(((($signed(j) + b[(i%3)*7 +: 7]) * (s1 * b)) * ((j << i) - s2))); end
 always_ff @(posedge ck2) if (v) s2 <= m2[b[2:0]];
 always_ff @(posedge clk) begin s3 <= (i - {s2, b}); if (16'd4) s3[2 +: 7] <= ((((s0[5:2] & a) < a[(i%3)*7 +: 7] ? (v * s1) : (i ^ s1)) >> i) <= (10'((w | w)) ^ {s1, s1}) ? {v, j[1:0]} : (((i + s0) ^ {s2[13:10], i}) * (c | {2{$signed(s2)}}))); s3[3] <= 16'd4; end
 always_comb begin s4 = '0; for (int k=0;k<8;k++) if (((8'd7 < ((s1 + s1) < (b - s3) ? (v - $signed(a)) : c[2:2]) ? {s0, s1} : 16'd1) == 10'(((s3 + b) & s3)) ? (a != c[4:2] ? !(($unsigned(s0) * c)) : c) : (s3 != ((s2[13:11] - $signed(s0)) * j[2:1]) ? {j, s1} : 14'({s2, s1}))) > k*3) begin s4 = 8'(k);  end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
