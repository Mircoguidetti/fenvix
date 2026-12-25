module dd1(input clk, input [2:0] a, output logic [3:0] v); assign v[0] = 0; always_ff @(posedge clk) v[3:1] <= a; endmodule
