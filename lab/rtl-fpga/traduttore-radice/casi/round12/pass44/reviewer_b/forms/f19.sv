`define FF(q,d) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '0; else q <= d;
module f19(input clk, rst_n, input [7:0] d, output logic [7:0] q); logic [7:0] a, b; `FF(a, d) `FF(b, a + 8'd1) `FF(q, a ^ b) endmodule
