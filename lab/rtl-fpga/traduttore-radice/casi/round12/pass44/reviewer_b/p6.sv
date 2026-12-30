typedef struct {logic clk; logic rst;} cr_t;
module p6(input cr_t c, input [7:0] d, output logic [7:0] q);
 always_ff @(posedge c.clk) if (c.rst) q<=0; else q <= d;
endmodule
