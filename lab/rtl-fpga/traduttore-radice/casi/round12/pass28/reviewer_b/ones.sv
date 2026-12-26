module ones(input clk, input [7:0] a, output [31:0] o1, output [7:0] o2, output [15:0] o3, output logic [15:0] q);
assign o1 = int'('1); assign o2 = 8'('1); assign o3 = 16'(a) + 4'('1);
always_ff @(posedge clk) q <= a + shortint'('1);
endmodule
