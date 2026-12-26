module top(input clk, input clk2, input e, input [3:0] a, output logic [3:0] q, output logic [3:0] r);
 logic g; always_ff @(posedge clk2) g <= e;
 always_ff @(posedge clk iff g) q <= a;
 always_ff @(negedge clk iff (clk2 | e)) r <= a + q;
endmodule
