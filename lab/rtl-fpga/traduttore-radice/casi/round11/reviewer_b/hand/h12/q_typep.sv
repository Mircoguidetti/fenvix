//C clk=2
module qt #(parameter type T = logic [3:0], parameter int N = 2)(input clk, input T d, output T q); T p [N]; always_ff @(posedge clk) begin p[0] <= d; for (int i = 1; i < N; i++) p[i] <= p[i-1]; end assign q = p[N-1]; endmodule
module q_typep(input clk, input [11:0] d, output [11:0] q); typedef struct packed {logic [7:0] a; logic [3:0] b;} t; qt #(.T(t), .N(3)) u(clk, d, q); endmodule
