//C clk=2
module s_act(input clk, input rst_n, input req, input ack, output reg q, output reg [3:0] n); initial n = 0; always @(posedge clk) q <= req; a: assert property (@(posedge clk) disable iff (!rst_n) req |-> ack) else n <= n + 1; endmodule
