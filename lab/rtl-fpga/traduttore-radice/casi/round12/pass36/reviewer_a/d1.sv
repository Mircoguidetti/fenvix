module d1(input logic clk, input logic [31:0] a, input logic [7:0] d, output logic [7:0] q, output logic [3:0] c);
 wire go = a == 32'h1234_5678; always_ff @(posedge go) q <= d; always_ff @(posedge clk) c <= c + 1; endmodule
