module t(input clk, input [1:0] h, g, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
e_t m [4], cur; // walk of a list
always_ff @(posedge clk) if (we) m[g] <= d;
always_comb begin cur = m[h]; for (int i = 0; i < 3; i++) if (!cur.mid[0]) cur = m[cur.nx]; q = cur; end
endmodule
