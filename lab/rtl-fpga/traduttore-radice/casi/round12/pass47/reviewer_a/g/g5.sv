module t(input clk, input [1:0] h, input [99:0] d, input we, output logic [99:0] q);
// the list goes through a register file read by a function with a static table and a packed array of structs with a field wider than 64
typedef struct packed {logic [65:0] a; logic [1:0] n; logic [31:0] b;} e_t; e_t [3:0] m; e_t w [2][4];
always_ff @(posedge clk) begin if (we) begin w[h[0]][w[0][h].n] = d; m[m[h].n] = d; end else w[1][w[1][h].n].a[65:2] = d[63:0]; q <= m[h] ^ w[1][h] ^ w[0][~h]; end
endmodule
