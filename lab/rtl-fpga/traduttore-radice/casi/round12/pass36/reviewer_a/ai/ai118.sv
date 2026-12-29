module ai118(input logic clk, rst_n, input logic [13:0] a, input logic signed [13:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [19:0] o1, output logic [6:0] o2, output logic [6:0] o3);
 logic [15:0] s0;
 logic [15:0] m0 [4];
 logic signed [19:0] s1;
 logic l1; wire g1;
 logic [6:0] s2;
 logic [6:0] s3;
 always_ff @(posedge clk) if (w)  begin m0[a[1:0]] <= &(({3{s0}} * {i, w})); end
 always_ff @(posedge clk) if (v) s0 <= m0[b[1:0]];
 always_latch if (!clk) l1 = a; assign g1 = clk & l1; always_ff @(posedge g1) s1 <= ({v, s0} - $unsigned(a));
 assign s2 = 32'sd2;
 assign s3 = j;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
