module x6(input clk, input [7:0] b, input [2:0] i, output logic [7:0] q); initial q <= 4; always @(posedge clk) begin q[3:0] <= b; q[7:4] <= i; end endmodule
