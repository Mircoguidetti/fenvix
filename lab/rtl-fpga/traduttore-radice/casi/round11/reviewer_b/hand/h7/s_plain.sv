//C clk=2
module s_plain(input clk, input rst_n, input req, input ack, output reg q); always @(posedge clk) q <= req; assert property (@(posedge clk) disable iff (!rst_n) req |-> ##1 ack); endmodule
