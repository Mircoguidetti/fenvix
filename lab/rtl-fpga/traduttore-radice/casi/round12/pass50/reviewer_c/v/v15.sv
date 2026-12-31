module v15 (input logic clk, rst_n, v, input logic [15:0] d, output logic [15:0] y, z); always_ff @(posedge clk or negedge rst_n) if (!rst_n) y <= 0; else if (v) y <= d; else y <= y + $past(d);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) z <= 0; else z <= z + 1; endmodule
