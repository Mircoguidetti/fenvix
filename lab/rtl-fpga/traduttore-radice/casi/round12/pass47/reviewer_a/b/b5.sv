module t(input clk, input [1:0] h, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
e_t m [2][4]; // two dimensions, a field of more than 64 bits, place through another array's copy
typedef struct packed {logic [79:0] x; logic [1:0] n;} f_t; f_t f [4];
always_ff @(posedge clk) begin if (we) f[f[h].n].x = d[79:0]; else f[h].n = d[1:0]; q <= {14'd0, f[h]}; end
endmodule
