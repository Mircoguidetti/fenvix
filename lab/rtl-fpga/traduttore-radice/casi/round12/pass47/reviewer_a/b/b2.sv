module t(input clk, input [1:0] h, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
e_t m [4]; // place through a function that is not inlined
function automatic logic [1:0] nx(input logic [1:0] a); /*verilator no_inline_task*/ return m[a].nx; endfunction
always_ff @(posedge clk) begin if (we) m[nx(h)] = d; q <= m[h]; end
endmodule
