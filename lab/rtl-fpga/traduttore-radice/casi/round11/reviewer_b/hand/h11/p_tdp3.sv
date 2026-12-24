//C clk=2,clk2=6@2
module p_tdp3(input clk, input clk2, input we_a, input we_b, input [1:0] aa, input [1:0] ab, input [7:0] da, input [7:0] db, output reg [7:0] qa, output reg [7:0] qb); reg [7:0] mem [0:3]; always @(posedge clk) begin if (we_a) mem[aa] <= da; qa <= mem[aa]; end always @(posedge clk2) begin if (we_b) mem[ab] <= db; qb <= mem[ab]; end endmodule
