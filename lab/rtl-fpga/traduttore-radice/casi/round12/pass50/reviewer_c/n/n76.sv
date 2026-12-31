module n76 (input logic clk, rst_n, v, r, input logic [15:0] d, output logic [15:0] y); clocking cb @(posedge clk); input d; endclocking always_ff @(posedge clk) y <= d; endmodule
