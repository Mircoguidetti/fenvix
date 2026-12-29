module ai140(input logic clk, rst_n, input logic [7:0] a, input logic signed [7:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [2:0] o0, output logic [19:0] o1, output logic [15:0] o2, output logic [2:0] o3, output logic [4:0] o4, output logic [7:0] o5);
 logic [2:0] s0;
 logic signed [19:0] s1;
 logic [15:0] s2;
 logic signed [2:0] s3;
 logic [4:0] s4;
 logic signed [7:0] s5;
 logic l5; wire g5;
 assign s0 = ((8'd6 << i) > 8'd7 ? 4'(((a[(i%2)*4 +: 4] * w) + (v != i ? j : a))) : (8'd7 <= {3{j[3:2]}} ? 8'((i ^ i)) : ((w * i) * (w & c[3:1]))));
 always_ff @(posedge clk) begin s1 <= {2{i}}; if (w) s1[2 +: 10] <= (((32'd0 + {2{j}}) & 16'd1) - w); s1[7] <= w; end
 assign s2 = ((((w * c) << j) * 16'sd1) - {2{s1}});
 assign s3 = ((s1 >= 7'((w << i)) ? {2{$signed(b)}} : ((s1 <<< 4) ^ (s0 + i))) * (16'sd2 >>> 2));
 assign s4 = (b[(i%2)*4 +: 4] * 4'(s0));
 always_latch if (!clk) l5 = b; assign g5 = clk & l5; always_ff @(posedge g5) s5 <= (-({b, i}) + 16'd4);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
