//C clk=2
module p_tdprst(input clk, input rst_n, input we_a, input we_b, input [1:0] aa, input [1:0] ab, input [7:0] da, input [7:0] db, output [7:0] qa); reg [7:0] mem [0:3]; integer i; always @(posedge clk or negedge rst_n) if (!rst_n) for (i = 0; i < 4; i = i + 1) mem[i] <= 0; else if (we_a) mem[aa] <= da; always @(posedge clk) if (we_b) mem[ab] <= db; assign qa = mem[aa]; endmodule
