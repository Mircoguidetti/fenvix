//C clk=2
module p_tdp(input clk, input we_a, input we_b, input [1:0] aa, input [1:0] ab, input [7:0] da, input [7:0] db, output reg [7:0] qa, output reg [7:0] qb); reg [7:0] mem [0:3]; always @(posedge clk) begin if (we_a) mem[aa] <= da; qa <= mem[aa]; end always @(posedge clk) begin if (we_b) mem[ab] <= db; qb <= mem[ab]; end endmodule
