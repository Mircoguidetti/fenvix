//T d_enum2
module d_enum2(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
typedef enum logic [2:0] {A=1,B=2,C=4} e_t; e_t e; always_ff @(posedge clk or negedge rst_n) if (!rst_n) e<=A; else e<=e.next(); assign y=e, z=0;
endmodule
