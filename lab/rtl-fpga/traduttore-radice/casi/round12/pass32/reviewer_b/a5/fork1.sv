module fork1(input clk, input [3:0] a, output logic [3:0] y, z); always @(posedge clk) begin fork y<=a; z<=y; join end endmodule
