module top(input clk, input clk2, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
 always_ff @(posedge (clk ^ clk2)) y <= y + a; always_ff @(negedge (clk | a[0])) z <= z + 1;
endmodule
