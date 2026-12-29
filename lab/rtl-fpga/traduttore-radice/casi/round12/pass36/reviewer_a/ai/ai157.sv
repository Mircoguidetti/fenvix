module ai157(input logic clk, rst_n, input logic [9:0] a, input logic signed [9:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [5:0] o0, output logic [0:0] o1, output logic [0:0] o2, output logic [4:0] o3);
 logic [5:0] s0;
 logic [0:0] s1;
 logic [0:0] s2;
 logic signed [4:0] s3;
 assign s0 = ((b - v) + ({2{i}} * (v <= (w == $signed(c) ? w : a) ? (b[6:5] ^ b[(i%2)*5 +: 5]) : (b | w))));
 always_ff @(posedge clk) begin s1 <= ({b[(i%2)*5 +: 5], i} ^ (({i, v} | 32'd1) + {3{$unsigned(j)}})); if ((4'd2 ^ i)) s1 <= ((8'($unsigned(s0)) + c) * ((s0 >> 2) != ((i * $signed(s0)) == (j + i) ? v : (a + b)) ? (($signed(s0) * v) - {3{v}}) : j)); end
 always_ff @(negedge clk) case (i[1:0]) 0: s2 <= (16'sd4 <<< 5); 1: s2 <= (((($unsigned(s0) + $signed(s0)) ^ (i << j)) * w) != w ? ((($unsigned(b) - b[9:3]) == s0[5:1] ? (s1 * $signed(b)) : (v * $signed(s0))) & ((c >= s0 ? i : v) & w)) : (32'd7 - |(^(s0)))); default: s2 <= {s1, j}; endcase
 assign s3 = (i >> i);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
