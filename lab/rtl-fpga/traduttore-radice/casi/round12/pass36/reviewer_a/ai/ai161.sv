module ai161(input logic clk, rst_n, input logic [19:0] a, input logic signed [19:0] b, input logic signed [4:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [19:0] o0, output logic [31:0] o1, output logic [15:0] o2, output logic [15:0] o3, output logic [19:0] o4);
 logic [19:0] s0;
 logic l0; wire g0;
 logic [31:0] s1;
 logic [31:0] m1 [4];
 logic [15:0] s2;
 logic [15:0] s3;
 logic [15:0] m3 [16];
 logic [19:0] s4;
 always_latch if (!clk) l0 = $unsigned(a); assign g0 = clk & l0; always_ff @(posedge g0) s0 <= 8'((((i >= i ? j : $signed(a)) <= (v + v) ? (i >>> 5) : i) * (c <<< j)));
 always_ff @(posedge clk) if (w)  begin m1[a[1:0]] <= (5'(s1) + ({2{s1}} ^ ($signed(s1) <<< j))); end
 always_ff @(posedge clk) if (v) s1 <= m1[2'(i)];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= '0; else if (s0) s2 <= ({s0, s1} - s0); else s2 <= s2 + 1;
 always_ff @(posedge clk) if (w)  begin m3[4'(j)] <= {s1, $signed(c)}; end
 always_ff @(posedge clk) if (v) s3 <= m3[4'(i)];
 assign s4 = ((~(4'd1) ^ (~(c) <<< 5)) >>> 5);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
