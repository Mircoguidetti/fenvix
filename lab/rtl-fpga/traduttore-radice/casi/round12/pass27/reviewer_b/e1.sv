module e1(input clk, input ck, input [7:0] a, output logic [7:0] o, q); always @(posedge clk or negedge clk) o <= o + a; always @(clk) q <= q + 1; endmodule
module e2(input clk, input ck, input [7:0] a, output logic [7:0] o, q); always @(posedge clk or posedge clk) o <= o + a; always @(posedge clk or posedge ck iff a[0]) q <= q + 1; endmodule
module e3(input clk, input ck, input [7:0] a, output logic [7:0] o, q); always @(clk or ck) if (clk) o <= a; else if (ck) q <= o; endmodule
module e4(input clk, input ck, input [7:0] a, output logic [7:0] o, q); always @(clk) if (clk) o = o + 1; always @(ck, a) if (ck) q = a; endmodule
module e5(input clk, input ck, input [7:0] a, output logic [7:0] o, q); wire n = ~clk; always_ff @(posedge n) o <= o + a; always_ff @(negedge n iff !clk or posedge ck) q <= o; endmodule
module e6(input clk, input ck, input [7:0] a, output logic [7:0] o, q); logic [7:0] m [0:3]; always_ff @(posedge clk) m[o[1:0]] <= a; always_ff @(negedge clk) begin o <= o + 1; q <= m[a[1:0]]; end endmodule
module e7(input clk, input ck, input [7:0] a, output logic [7:0] o, q); logic [3:0] g; assign g = {clk, ck, clk & ck, clk | ck}; for (genvar i = 0; i < 4; i++) always_ff @(posedge g[i]) o[2*i +: 2] <= o[2*i +: 2] + a[2*i +: 2]; always_ff @(negedge g[a[1:0]]) q <= q + 1; endmodule
module e8(input clk, input ck, input [7:0] a, output logic [7:0] o, q); always_ff @(posedge clk) begin o <= a; o[3:0] <= o[7:4]; end always_ff @(posedge clk) if (ck) q <= {q[6:0], ck ^ clk}; endmodule
