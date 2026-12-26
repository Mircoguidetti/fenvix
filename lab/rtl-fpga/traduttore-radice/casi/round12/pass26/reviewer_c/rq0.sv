module rq0(input clk, input [7:0] a, output logic [7:0] q, r); logic e; always @(posedge clk) e = a[0]; always @(posedge clk iff e) q <= a; always @(posedge clk iff !e) r <= a; endmodule
