module ai145(input logic clk, rst_n, input logic [26:0] a, input logic signed [26:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [2:0] o0, output logic [7:0] o1, output logic [8:0] o2, output logic [15:0] o3);
 logic [2:0] s0;
 logic [7:0] s1;
 logic [7:0] m1 [6];
 logic signed [8:0] s2;
 logic signed [15:0] s3;
 always_ff @(posedge clk) case (i[1:0]) 0: s0 <= ((({3{j}} >>> 2) > $signed(c) ? c : (c - w)) >>> j); 1: s0 <= v; default: s0 <= ((((v >= b ? v : j) + (b + j[3:2])) + ((b != c[4:3] ? w : c) < (a[25:24] & w) ? (b | w) : ($signed(b) <<< 9))) * ~(((w - b) >>> 2))); endcase
 always_ff @(posedge clk) if (w) if (32'(3'(j)) < 6) begin for (int k=0;k<1;k++) if (a[k%27]) m1[3'(j)][k*8 +: 8] <= 8'((((((i ^ $signed(s1)) == {b, i} ? ($unsigned(s1) + s1) : v) + (s0 >>> j)) | ~(9'(12'(s0))))) >> (8*k)); end
 assign s1 = m1[b[2:0]];
 assign s2 = ((s0 > (v * (s1 * s0)) ? {c, j} : 8'sd0) <= v ? (((i - a[25:23]) >>> i) >> i) : (c & {a, b}));
 assign s3 = s2;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
