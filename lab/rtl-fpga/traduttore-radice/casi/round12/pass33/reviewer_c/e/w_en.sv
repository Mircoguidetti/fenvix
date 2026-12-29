module s(input clk, input [3:0] d, input en = 1'b1, output logic [3:0] q); always_ff @(posedge clk) if (en) q <= d; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic off = 1'b0; s u(.clk, .d, .en(off), .q(o)); assign n = 0; endmodule
