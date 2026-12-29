module ga6(input logic clk, rst_n, input logic [31:0] a, output logic [31:0] q); logic [31:0] r; `define FF(q,d,rv) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q<=rv; else q<=d;
 `FF(r,a,32'h1)
 `FF(q,r^{r[0],r[31:1]},'0)
 assert property (@(posedge clk) disable iff (!rst_n) a==a); endmodule
