module top(input clk, input [3:0] a, output logic [3:0] y);
 logic e; always @(posedge clk) e = a[0]; always_ff @(posedge clk iff e) y <= y + a;
endmodule
