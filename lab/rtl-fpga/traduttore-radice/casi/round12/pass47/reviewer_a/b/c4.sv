module t(input clk, input [1:0] h, g, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
logic [7:0][95:0] m; e_t cur; // packed table
always_ff @(posedge clk) if (we) m[g] <= d;
always_ff @(posedge clk) begin cur = m[cur.nx]; q <= cur; end
endmodule
