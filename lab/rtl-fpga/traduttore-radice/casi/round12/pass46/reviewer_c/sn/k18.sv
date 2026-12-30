module k18(input clk, input [15:0] a, b, output logic [31:0] p, output logic [15:0] q, r); always_ff @(posedge clk) begin p <= a ** 2; q <= b != 0 ? a / b : '1; r <= b != 0 ? a % b : a; end endmodule
