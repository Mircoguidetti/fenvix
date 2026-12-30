module t(input clk, input [1:0] h, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
logic [95:0] m [4]; // swap and rotate with the same element, or another one
always_ff @(posedge clk) begin if (we) m[h] = {m[d[1:0]][31:0], m[h][95:32]}; else m[d[1:0]] = {d[31:0], m[h][31:0], m[h][95:64]}; q <= m[h]; end
endmodule
