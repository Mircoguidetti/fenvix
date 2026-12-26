module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule




module z5(input clk, input [7:0] a, output [15:0] o); typedef struct packed {logic [1:0] k; logic [5:0] v;} e; e q [2:-1]; always_ff @(posedge clk) begin q[2] <= a; for (int i = 1; i >= -1; i--) q[i] <= q[i+1]; end assign o = {q[-1].v, q[0].k, q[1]}; endmodule















