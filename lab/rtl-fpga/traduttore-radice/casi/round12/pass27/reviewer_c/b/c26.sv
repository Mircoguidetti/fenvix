module top(input clk, input clk2, input rst_n, input [3:0] a, output logic [3:0] y);
 always_ff @(posedge clk iff rst_n) if (clk2) y <= a; else y <= '0;
endmodule
