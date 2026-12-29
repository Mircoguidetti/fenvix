typedef struct packed { logic [1:0] a; logic [1:0] b; } st;
module s(input clk, input [3:0] d, output st q); always_ff @(posedge clk) q <= st'(q + d); endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] r); st w = '{a: 2, b: 1}; s u(.clk, .d, .q(w)); assign o = w; always @(w) r = r + 1; endmodule
