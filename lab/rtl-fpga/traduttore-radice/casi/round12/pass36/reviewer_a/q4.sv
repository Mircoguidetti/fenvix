module q4 #(parameter logic signed [31:0] K = -1)(input logic clk, input logic signed [31:0] u, v, w, z, output logic signed [31:0] q);
 always_ff @(posedge clk) q <= (u * v + w - z) / K; endmodule
