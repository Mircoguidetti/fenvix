module ea9(input logic clk, input logic signed [39:0] a, b, output logic signed [39:0] q, output logic signed [63:0] r); always_ff @(posedge clk) begin q<=a/b; r<=a/b; end endmodule
