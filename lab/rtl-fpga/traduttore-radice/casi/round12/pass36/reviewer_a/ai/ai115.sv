module ai115(input logic clk, rst_n, input logic [7:0] a, input logic signed [7:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [19:0] o1, output logic [31:0] o2, output logic [3:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [4:0] o6, output logic [3:0] o7);
 logic signed [7:0] s0;
 logic [19:0] s1;
 logic [31:0] s2;
 logic [31:0] m2 [8];
 logic signed [3:0] s3;
 logic [7:0] s4;
 logic [7:0] s5;
 logic l5; wire g5;
 logic [4:0] s6;
 logic [3:0] s7;
 assign s0 = (|(((i >> j) >>> 2)) > {2{b}} ? $signed(b) : (((i >> 2) == 16'sd4 ? {i, $signed(j)} : ($signed(b) + j[3:2])) <= j[3:2] ? ((b - c) * {2{j}}) : {3{$signed(c)}}));
 always_ff @(posedge clk) begin s1 <= ((b + {s0[5:4], j}) <<< j); if (4'($signed(b))) s1 <= (|((4'($signed(a)) - 7'(s0))) * w); end
 always_ff @(posedge clk) if (w)  begin m2[3'(j)] <= {s1[18:0], v}; end
 assign s2 = m2[b[2:0]];
 assign s3 = v;
 assign s4 = ((((s3 - i) * {2{w}}) & ((j < i ? $signed(s3) : s0) & (i | i))) - (s3 << i));
 always_latch if (!clk) l5 = s2[30:20]; assign g5 = clk & l5; always_ff @(posedge g5) s5 <= 16'sd4;
 assign s6 = $signed(s4);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s7 <= '0; else if (((s2[18:9] == $signed(s2) ? j[1:1] : $signed(j)) < s4 ? j : 16'd0)) s7 <= ((8'((s3 & s1)) * 7'(($signed(s6) - s0))) - 7'({$unsigned(s0), $unsigned(s3)})); else s7 <= s7 - (((({3{i}} >= (s3[1:0] & s4) ? $signed(s4) : $unsigned(s4)) >> 4) + s3));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
