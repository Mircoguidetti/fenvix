module t(input clk, input [1:0] h, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
logic [3:0][95:0] m; // packed
always_ff @(posedge clk) begin if (we) m[m[h][1:0]] = d; q <= m[h]; end
endmodule
