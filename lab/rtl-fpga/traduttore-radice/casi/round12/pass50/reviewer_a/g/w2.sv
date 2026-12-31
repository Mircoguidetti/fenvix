typedef struct packed {logic v; logic [2:0] a; logic [4:0] d;} e_t;
module t(input clk, input [1:0] r, input [4:0] k, input we, input [4:0] d, output e_t [2:0][31:0] q);
 always_ff @(posedge clk) if (we) q[r][k].d <= d;
endmodule
