// reset with test bypass, gated clock
module c4(input logic clk, rst_n, tm, trst_n, input logic e, input logic [3:0] d, output logic [3:0] q); wire rn = tm ? trst_n : rst_n; logic l; always_latch if (!clk) l = e | tm; wire g = clk & l; always_ff @(posedge g or negedge rn) if (!rn) q <= 0; else q <= d; endmodule
