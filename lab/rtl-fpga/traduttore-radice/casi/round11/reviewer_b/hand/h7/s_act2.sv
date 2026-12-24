//C clk=2
module s_act2(input clk, input rst_n, input req, input ack, output reg q, output reg bad); initial bad = 0; always @(posedge clk) begin q <= req; a: assert (!(req && ack)) else bad <= 1'b1; end endmodule
