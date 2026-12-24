//C clk=2
module s_cover(input clk, input rst_n, input req, input ack, output reg q); always @(posedge clk) q <= req; c: cover property (@(posedge clk) req ##1 ack); endmodule
