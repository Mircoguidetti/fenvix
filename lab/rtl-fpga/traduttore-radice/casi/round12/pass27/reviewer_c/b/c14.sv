module top(input clk, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
 always_ff @(posedge clk iff a[0], negedge clk iff a[1]) y <= y + a;
 always_ff @(posedge clk iff a[0] or posedge clk iff a[1]) z <= z + a;
endmodule
