package p; typedef struct packed { logic clk, rst_n; } cr_t; endpackage
module t import p::*; (input cr_t cr, input logic [7:0] d, output logic [7:0] q); always_ff @(posedge cr.clk or negedge cr.rst_n) if (!cr.rst_n) q <= 0; else q <= d; endmodule
