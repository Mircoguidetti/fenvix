
module clk_or (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic en; always_latch if (clk) en = ~v; wire g = clk | en; always_ff @(posedge g) y <= d;
endmodule
