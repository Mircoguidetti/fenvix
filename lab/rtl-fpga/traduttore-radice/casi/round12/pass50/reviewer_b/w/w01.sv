module w01(input logic clk, input logic [2:0] r, input logic [2:0] d, output logic [4:0][2:0] t); always_ff @(posedge clk) t[r] <= d; endmodule
