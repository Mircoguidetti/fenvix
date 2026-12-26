module top(input clk, input clk2, input [3:0] a, output logic [3:0] y [2]);
 for (genvar g=0; g<2; g++) begin : b logic en; always_ff @(negedge clk) en <= a[g]; if (g) always_ff @(posedge clk iff en) y[g] <= a; else always_ff @(posedge clk2 iff en) y[g] <= a; end
endmodule
