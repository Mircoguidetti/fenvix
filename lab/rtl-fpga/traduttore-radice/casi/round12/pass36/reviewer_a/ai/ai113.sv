module ai113(input logic clk, ck2, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [6:0] o0, output logic [15:0] o1, output logic [19:0] o2, output logic [2:0] o3);
 logic signed [6:0] s0;
 logic signed [15:0] s1;
 logic [19:0] s2;
 logic signed [2:0] s3;
 always_ff @(negedge clk) case (i[1:0]) 0: s0 <= ((a | (32'd6 & (v * $signed(j)))) | ((i >> j) >>> i)); 1: s0 <= ($signed(j) | (($unsigned(a) * (j != w ? $signed(j) : a[25:3])) & 7'((w * j))));  endcase
 always_ff @(posedge clk) begin s1 <= 4'sd6; if (i) s1 <= w; end
 always_ff @(negedge clk) case (i[1:0]) 0: s2 <= (32'sd2 & 8'd2); 1: s2 <= 32'd4; default: s2 <= {3{a}}; endcase
 always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) s3 <= '0; else if (((|(($signed(b) > c ? v : a)) - (($signed(a) + c) * (s2 >= s0 ? s1 : c))) < s2[18:16] ? (({2{s2[16:13]}} & (b[14:1] | w)) - 32'd4) : (((v + i) - (s2 + $signed(s1))) < ((s1 >> 7) * v) ? 16'sd4 : ((v & $signed(s1)) > s2 ? (s1 + a) : ($unsigned(s0) - $signed(s1)))))) s3 <= (8'sd0 * 32'd0); else s3 <= ({v, s0} ^ 4'sd3);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
