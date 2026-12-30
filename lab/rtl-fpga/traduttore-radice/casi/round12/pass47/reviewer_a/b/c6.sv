module t(input clk, input [1:0] h, g, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
e_t m [4]; logic [95:0] v; // a shift by a part of itself, a choice made by itself
always_ff @(posedge clk) begin if (we) m[g] = d; v = v[0] ? v >> v[6:1] : m[v[2:1]] + v; q <= v; m[h] = m[h][1:0] == 2 ? m[g] : {m[h][63:0], m[h][95:64]}; end
endmodule
