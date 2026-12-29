module ai156(input logic clk, rst_n, input logic [19:0] a, input logic signed [19:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [0:0] o1, output logic [2:0] o2, output logic [4:0] o3, output logic [5:0] o4, output logic [4:0] o5);
 logic signed [15:0] s0;
 logic [0:0] s1;
 logic signed [2:0] s2;
 logic [4:0] s3;
 logic signed [5:0] s4;
 logic signed [4:0] s5;
 assign s0 = {2{v}};
 assign s1 = a;
 always_ff @(negedge clk) case (i[1:0]) 0: s2 <= &({v, v}); 1: s2 <= {c, $unsigned(s0)};  endcase
 assign s3 = {s2, w};
 assign s4 = (s0 << j);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s5 <= '0; else if (((s1 != 5'(v) ? ((s0 <<< 5) - (a | s4)) : (($unsigned(s3) * s4) + (w >> 2))) & a)) s5 <= (({s3, i} <= (($signed(s0) * $unsigned(s0)) == (i - s2) ? (s0[8:2] >>> j) : (s2 * v)) ? 4'd0 : 8'd3) * 5'(({$signed(j), s1} * |(c)))); else s5 <= 5'(((($signed(b) > s0 ? s0 : s3) * ($signed(s3) >> j)) & 8'sd3));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
