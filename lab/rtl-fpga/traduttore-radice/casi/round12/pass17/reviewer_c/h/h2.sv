module c #(parameter type T = logic [3:0]) (input clk, input T d, output T q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [7:0] d, output logic [7:0] o); typedef struct packed {logic [2:0] a; logic [4:0] b;} s; c #(.T(s)) u(.clk, .d(d), .q(o)); endmodule
