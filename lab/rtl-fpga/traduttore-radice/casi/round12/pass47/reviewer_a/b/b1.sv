module t(input clk, input [1:0] h, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
e_t m [4]; // place kept in a local variable
always_ff @(posedge clk) begin automatic logic [1:0] k = m[h].nx; if (we) m[k] = d; q <= m[h]; end
endmodule
