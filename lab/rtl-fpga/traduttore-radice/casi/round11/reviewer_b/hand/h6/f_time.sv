//C clk=2
module f_time(input clk, output reg [3:0] q); always @(posedge clk) q <= $time; endmodule
