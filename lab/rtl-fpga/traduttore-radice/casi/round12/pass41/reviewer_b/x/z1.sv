module z1(input logic clk, input logic [3:0] a, input logic [1:0] s, output logic [15:0] sh); always_ff @(posedge clk) sh[a-:2] <= s; endmodule
