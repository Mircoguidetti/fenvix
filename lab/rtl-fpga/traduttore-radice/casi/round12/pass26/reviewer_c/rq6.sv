module rq6(input clk, input [7:0] a, output logic [7:0] q, r); logic e; always @(posedge clk) e <= a[0]; always @(e iff a[1]) q <= a; always @(posedge e iff !q[0]) r <= q; endmodule
