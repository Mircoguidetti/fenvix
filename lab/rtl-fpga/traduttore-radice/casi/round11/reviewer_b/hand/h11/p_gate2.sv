//C clk=2
module p_gate2(input clk, input ea, input eb, input [1:0] aa, input [1:0] ab, input [7:0] da, input [7:0] db, output [7:0] q); reg la, lb; always @* if (!clk) la = ea; always @* if (!clk) lb = eb; wire ga = clk & la, gb = clk & lb; reg [7:0] mem [0:3]; always @(posedge ga) mem[aa] <= da; always @(posedge gb) mem[ab] <= db; assign q = mem[aa]; endmodule
