//C clk=2
module f_prop(input clk, input rst_n, input req, input ack, output reg [3:0] n); default clocking cb @(posedge clk); endclocking default disable iff (!rst_n); property p; req |=> ack; endproperty a1: assert property (p) else n <= n + 1; c1: cover property (req ##1 ack); always @(posedge clk) if (!rst_n) n <= 0; endmodule
