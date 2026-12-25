//T d_enumn
module d_enumn(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
typedef enum logic [2:0] {A,B,C,D,E} e_t; e_t e; always_ff @(posedge clk or negedge rst_n) if (!rst_n) e<=A; else if (s) e<=e.next(); else e<=e_t'(e.prev()); assign y=e, z=e.num()+(e==e.last());
endmodule
