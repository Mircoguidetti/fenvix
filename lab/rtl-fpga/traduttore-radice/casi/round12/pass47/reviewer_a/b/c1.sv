module t(input clk, input [1:0] h, g, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
e_t m [4]; 
always_ff @(posedge clk) begin if (we) m[g] = d; else m[h] = m[m[h].nx]; q <= m[h]; end
endmodule
