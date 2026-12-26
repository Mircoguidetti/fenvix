module x6(input clk, input [7:0] d, output logic [7:0] o, output e1);
typedef enum logic [1:0] {A, B, C} e_t; function automatic e_t nx(input e_t s); case (s) A: return B; B: return C; default: return A; endcase endfunction
localparam e_t K = nx(nx(A)); assign e1 = K != C; e_t s; always_ff @(posedge clk) s <= nx(s); assign o = s; endmodule
