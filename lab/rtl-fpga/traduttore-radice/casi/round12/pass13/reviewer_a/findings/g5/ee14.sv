module ee14(input clk, input [7:0] a, output logic [7:0] y); wire r = 1; logic [7:0] t; 
 always @(posedge r) t = t + 1; always_latch if (a[0]) y = t; endmodule
