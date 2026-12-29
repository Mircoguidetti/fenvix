module ai194(input logic clk, rst_n, input logic [17:0] a, input logic signed [17:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [8:0] o0, output logic [9:0] o1, output logic [8:0] o2, output logic [8:0] o3, output logic [19:0] o4);
 logic signed [8:0] s0;
 logic signed [9:0] s1;
 logic [8:0] s2;
 logic l2; wire g2;
 logic [8:0] s3;
 logic [19:0] s4;
 always_ff @(negedge clk) case (i[1:0]) 0: s0 <= {v, v}; 1: s0 <= (((a[13:13] & ($signed(b) - a)) + (b > (i <<< 2) ? ($signed(j) + v) : (i << j))) ^ (|(12'(v)) * ((a ^ i) < (b[13:11] - j) ? ($unsigned(c) & w) : (w + j))));  endcase
 assign s1 = ((((i == a ? i : s0) != ($signed(a) - a) ? (b != i ? v : a) : b) * (s0 * (b | a))) + (($signed(b) * {3{c[7:5]}}) <<< 9));
 always_latch if (!clk) l2 = v; assign g2 = clk & l2; always_ff @(posedge g2) s2 <= 32'sd0;
 always_ff @(posedge clk) begin s3 <= (!($signed(s0)) + (8'd7 & (b[14:8] == (s0[8:6] + s2) ? v : 16'd0))); if (^(s1)) s3 <= ((8'sd2 + {2{v}}) ^ 9'(!(-(b)))); end
 always_ff @(posedge clk) begin s4 <= i; if ((s3[5:5] == {j, $unsigned(s3)} ? 8'd0 : s2)) s4 <= ^(|(((s3 <= w ? i : i) - (s1 - $unsigned(j))))); end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
