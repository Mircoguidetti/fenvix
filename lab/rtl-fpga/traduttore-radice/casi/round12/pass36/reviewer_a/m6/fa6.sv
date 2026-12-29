module fa6(input logic clk, input logic [0:15] v, input logic signed [4:0] a, output logic q); always_ff @(posedge clk) q<=v[a]; endmodule
