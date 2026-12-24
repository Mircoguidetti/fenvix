//C clk=2
module r_swap(input clk, input [127:0] d, output reg [127:0] r); always @(posedge clk) begin r[63:0] <= r[127:64] ^ d[63:0]; r[127:64] <= r[63:0] + d[127:64]; end endmodule
