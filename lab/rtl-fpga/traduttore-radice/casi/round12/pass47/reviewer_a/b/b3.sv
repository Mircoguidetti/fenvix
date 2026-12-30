module t(input clk, input [1:0] h, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
e_t m [4]; // written inside a task that is not inlined
task automatic put(input logic [1:0] a, input logic [95:0] x); /*verilator no_inline_task*/ m[m[a].nx] = x; endtask
always_ff @(posedge clk) begin if (we) put(h, d); q <= m[h]; end
endmodule
