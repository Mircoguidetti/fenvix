module ai127(input logic clk, ck2, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [7:0] o1, output logic [17:0] o2, output logic [0:0] o3, output logic [15:0] o4, output logic [19:0] o5, output logic [7:0] o6, output logic [0:0] o7);
 logic [7:0] s0;
 logic [7:0] m0 [4];
 logic [7:0] s1;
 logic [17:0] s2;
 logic signed [0:0] s3;
 logic [15:0] s4;
 logic [19:0] s5;
 logic signed [7:0] s6;
 logic signed [0:0] s7;
 always_ff @(posedge ck2) if (w)  begin m0[a[1:0]] <= (16'd0 ^ 4'd1); end
 always_ff @(posedge ck2) if (v) s0 <= m0[2'(i)];
 always_comb begin s1 = '0; for (int k=0;k<8;k++) if ($signed(c) > k*3) begin s1 = 8'(k);  end end
 always_ff @(posedge clk) begin s2 <= 4'd1; if ((($signed(s1) <= $signed(s0) ? ((s0 * $signed(s0)) >> i) : 8'd6) - (((a & w) & w) * |({3{s0}})))) s2 <= 4'd3; end
 assign s3 = {2{i}};
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if (~(s3)) s4 <= 4'd4; else s4 <= s4 + 1;
 always_ff @(posedge clk) begin s5 <= 32'd2; if ((((s1 & (s2 * a[30:27])) <<< j) >= i ? 12'(((v * s2) >>> 2)) : 16'sd4)) s5 <= 18'(s4); end
 always_comb begin s6 = '0; for (int k=0;k<8;k++) if ({2{c}} > k*3) begin s6 = 8'(k); break; end end
 assign s7 = (((b[(i%4)*9 +: 9] >>> 9) * ((s1 <= $signed(s0) ? b : v) <= (s6 | $unsigned(s0)) ? (c | c) : ($unsigned(s4) ^ v))) - (({s2[17:15], w} < ($signed(s5) ^ s2) ? (s4[15:11] + s4) : (s0 >>> j)) * 32'sd6));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
