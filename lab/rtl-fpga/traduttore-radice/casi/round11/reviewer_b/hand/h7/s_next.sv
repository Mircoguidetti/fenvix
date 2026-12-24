//C clk=2
module s_next(input clk, input rst_n, input req, input ack, output reg q); always @(posedge clk) q <= req; a: assert property (@(posedge clk) disable iff (!rst_n) req |=> ack) else $error("no"); endmodule
