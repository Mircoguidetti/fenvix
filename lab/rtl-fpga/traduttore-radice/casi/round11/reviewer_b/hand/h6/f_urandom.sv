//C clk=2
module f_urandom(input clk, output reg [3:0] q); always @(posedge clk) q <= $urandom; endmodule
