module e02c(input clk, rst_n, set_n, input [3:0] d, output logic [3:0] q, output logic s); // set and reset
always_ff @(posedge clk or negedge rst_n or negedge set_n) if (!rst_n) q <= '0; else if (!set_n) q <= '1; else q <= d; always_ff @(posedge clk or posedge q[3]) if (q[3]) s <= 1; else s <= d[0]; endmodule
