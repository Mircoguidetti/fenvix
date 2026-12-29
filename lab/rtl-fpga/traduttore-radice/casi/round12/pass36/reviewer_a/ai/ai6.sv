module ai6(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [12:0] o0, output logic [2:0] o1, output logic [59:0] o2, output logic [59:0] o3, output logic [64:0] o4, output logic [7:0] o5);
 logic signed [12:0] s0;
 logic signed [2:0] s1;
 logic signed [59:0] s2;
 logic signed [59:0] s3;
 logic signed [64:0] s4;
 logic [7:0] s5;
 logic [7:0] m5 [6];
 assign s0 = j;
 assign s1 = (w * (s0[5:4] <<< 2));
 always_ff @(posedge clk) begin s2 <= 4'sd4; if (({i, s1} * {2{s1}})) s2 <= a[17:6]; end
 assign s3 = &(s2[31:19]);
 assign s4 = $signed(s2);
 always_ff @(posedge clk) if (w) if (32'(a[2:0]) < 6) begin m5[a[2:0]] <= ((s2 + ({2{s1}} - !(s1))) + ((($unsigned(s0) & s1) * s4) == {w, s1} ? ({3{s2}} - (s5 <<< 2)) : (s5[4:2] + {2{s2[53:39]}}))); end
 always_ff @(posedge clk) if (v) s5 <= m5[b[2:0]];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
