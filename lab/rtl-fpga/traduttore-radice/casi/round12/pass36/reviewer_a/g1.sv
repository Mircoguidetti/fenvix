module g1(input logic clk, input logic [31:0] a, b, input logic [7:0] d, output logic [7:0] q, output logic [7:0] k);
 logic [7:0] mode = 8'h3; always_ff @(posedge clk) begin if (a - b == 32'h77) mode <= d; q <= mode ^ d; end
 always_ff @(posedge clk) if (a * b == 32'h1234567) k <= d; endmodule
