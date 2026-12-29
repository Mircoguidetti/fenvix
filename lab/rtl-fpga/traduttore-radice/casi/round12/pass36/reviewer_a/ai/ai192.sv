module ai192(input logic clk, rst_n, input logic [11:0] a, input logic signed [11:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [7:0] o1, output logic [15:0] o2, output logic [7:0] o3, output logic [15:0] o4, output logic [19:0] o5, output logic [4:0] o6);
 logic [15:0] s0;
 logic [7:0] s1;
 logic [15:0] s2;
 logic [15:0] m2 [4];
 logic signed [7:0] s3;
 logic [15:0] s4;
 logic [15:0] m4 [6];
 logic [19:0] s5;
 logic [4:0] s6;
 always_ff @(posedge clk) begin s0 <= (8'(((i * b[(i%3)*4 +: 4]) << 2)) | ((8'd3 & 16'sd6) ^ ((a != $signed(b) ? c[1:0] : j) != (c[0:0] * i) ? ($signed(b) <<< 2) : (j[1:1] ^ c[0:0])))); if (((w != ((b >>> 4) < (i >>> 4) ? {b, b} : (i <= i ? $signed(j) : v)) ? w : c) >> j)) s0[6 +: 8] <= ((((w != v ? i : $unsigned(c)) << 4) + (32'd6 << 4)) * (((b[9:5] >= a[(i%3)*4 +: 4] ? i : i) << 4) <= (c | -(w)) ? (&(i) - b) : ({3{w}} & b))); s0[2] <= ((w != ((b >>> 4) < (i >>> 4) ? {b, b} : (i <= i ? $signed(j) : v)) ? w : c) >> j); end
 assign s1 = ^(b);
 always_ff @(posedge clk) if (w)  begin m2[a[1:0]] <= (s2[4:3] + $signed(s0)); end
 assign s2 = m2[b[1:0]];
 always_comb begin s3 = '0; for (int k=0;k<8;k++) if ((((($unsigned(b) >= i ? w : w) | a[(i%3)*4 +: 4]) + $signed(s2)) < (4'sd5 ^ (4'd2 <= {3{w}} ? ($unsigned(s0) + b) : w)) ? (8'((v + s0)) <<< j) : -(((i - v) << i))) > k*3) begin s3 = 8'(k);  end end
 always_ff @(posedge clk) if (w) if (32'(3'(j)) < 6) begin m4[3'(j)] <= (7'(({s0, $signed(s0)} + ($unsigned(s0) >= s1[6:3] ? s3[0:0] : v))) >>> i); end
 always_ff @(posedge clk) if (v) s4 <= m4[b[2:0]];
 always_ff @(posedge clk) case (i[1:0]) 0: s5 <= (8'(a) * ((s4 | i) << j)); 1: s5 <= j; default: s5 <= (~(((s0 > b[8:5] ? s0 : c) - (s4 != i ? s1 : s4))) | $signed(s1)); endcase
 assign s6 = $unsigned(s3);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
