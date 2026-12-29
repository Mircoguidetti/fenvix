module ai187(input logic clk, rst_n, input logic [26:0] a, input logic signed [26:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [19:0] o0, output logic [2:0] o1, output logic [8:0] o2, output logic [8:0] o3, output logic [19:0] o4);
 logic signed [19:0] s0;
 logic signed [2:0] s1;
 logic l1; wire g1;
 logic signed [8:0] s2;
 logic signed [8:0] s3;
 logic signed [19:0] s4;
 logic l4; wire g4;
 always_ff @(posedge clk) begin s0 <= j; if ((((^(w) == 4'd0 ? a : (a[26:23] - c)) > ({$signed(c), $unsigned(a)} + w) ? b : ((c + c) >> i)) * {2{c}})) s0 <= ((({j, $signed(b)} & 16'd1) <= ((j - $unsigned(j)) << 2) ? 8'd1 : ((i + c) | (a != $signed(a) ? b : a))) | $unsigned(j)); end
 always_latch if (!clk) l1 = i; assign g1 = clk & l1; always_ff @(posedge g1) s1 <= {s0, v};
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= '0; else if (s0) s2 <= i; else s2 <= s2 + 1;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if ({2{s1}}) s3 <= ((((s2 * w) > (s0 * s1) ? (s2 ^ $signed(s2)) : (s0 & b)) | (b & 8'd0)) * $signed(s2)); else s3 <= s3 - (~(i));
 always_latch if (!clk) l4 = s0; assign g4 = clk & l4; always_ff @(posedge g4) s4 <= {s1, v};
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
