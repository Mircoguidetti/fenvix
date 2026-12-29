module fa4(input logic clk, input logic [0:31] v, input logic [1:0] p, output logic [7:0] q, r); always_ff @(posedge clk) begin q<=v[{p,3'b0} +: 8]; r<=v[{p,3'b0}+3 +: 8]; end endmodule
