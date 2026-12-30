module k06(input clk, input [7:0] a [4], output logic [7:0] y); always_ff @(posedge clk) y <= a.xor(); endmodule
