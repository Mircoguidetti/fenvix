module n70 (input logic clk, rst_n, v, r, input logic [15:0] d, output logic [15:0] y); default clocking @(posedge clk); endclocking always_ff @(posedge clk) y <= d; endmodule
