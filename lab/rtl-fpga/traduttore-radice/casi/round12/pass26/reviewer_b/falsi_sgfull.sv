//C clk=2
module sgfull(input clk, input [7:0] a, b, output logic signed [15:0] p, output [15:0] q); always_ff @(posedge clk) p <= $signed(a[7:0]) * $signed(b[7:0]); assign q = $signed(a[7:0]) >>> 1; endmodule
