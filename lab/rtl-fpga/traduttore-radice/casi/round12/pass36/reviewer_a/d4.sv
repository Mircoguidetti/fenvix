module d4(input logic clk, por_n, wdog_n, input logic [15:0] key, input logic [7:0] d, output logic [7:0] q);
 // reset made inside: a software reset with a key
 wire rn = por_n & ~(key == 16'hBEEF); always_ff @(posedge clk or negedge rn) if (!rn) q <= 0; else q <= q + d; endmodule
