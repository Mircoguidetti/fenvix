//C clk=2
module l_b(input clk, input rst_n, input we_a, input we_b, input [1:0] aa, input [1:0] ab, input [7:0] da, input [7:0] db, output [7:0] qa); logic [7:0] mem [0:3]; always_ff @(posedge clk iff we_a) mem[aa] <= da; always_ff @(posedge clk) if (we_b) mem[ab] <= db; assign qa = mem[aa]; endmodule
