//C clk=2
module l_a(input clk, input we_a, input we_b, input [1:0] aa, input [1:0] ab, input [7:0] da, input [7:0] db, output reg [7:0] qa, output reg [7:0] qb); logic [7:0] mem [0:3]; always_ff @(posedge clk iff we_a) mem[aa] <= da; always_ff @(posedge clk iff we_b) mem[ab] <= db; always_ff @(posedge clk) begin qa <= mem[aa]; qb <= mem[ab]; end endmodule
