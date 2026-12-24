//C clk=2
module r_swap2(input clk, input [95:0] d, output reg [95:0] r); always @(posedge clk) begin r[31:0] <= r[95:64] ^ d[31:0]; r[63:32] <= r[31:0] + d[63:32]; r[95:64] <= r[63:32] & d[95:64]; end endmodule
