module v2(input clk, rst_n, input [2:0] g, input [7:0] d, output logic [7:0] q [3], output logic [7:0] z); typedef struct packed {logic ck; logic rn;} cr_t; cr_t [2:0] c; logic [2:0] ck;
 for (genvar i=0;i<3;i++) begin : k logic e; always_latch if (!clk) e <= g[i]; assign ck[i] = clk & e; assign c[i] = '{ck: ck[i], rn: rst_n}; always_ff @(posedge c[i].ck or negedge c[i].rn) if (!c[i].rn) q[i] <= '0; else q[i] <= d + 8'(i); end
 always_ff @(posedge clk) z <= q[0] ^ q[1] ^ q[2]; endmodule
