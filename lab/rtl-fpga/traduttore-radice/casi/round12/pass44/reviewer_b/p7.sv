typedef struct packed {logic clk; logic rst;} cr_t;
module p7(input cr_t [1:0] c, input [7:0] d, output logic [7:0] q [2]);
 for (genvar i=0;i<2;i++) always_ff @(posedge c[i].clk or posedge c[i].rst) if (c[i].rst) q[i]<=0; else q[i] <= d;
endmodule
