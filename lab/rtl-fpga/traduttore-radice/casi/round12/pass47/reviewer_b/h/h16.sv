module h16(input logic clk, input logic [7:0] a, b, output logic [15:0] y); logic [15:0] m; always_comb m = a * b; always_ff @(posedge clk) y <= (* use_dsp = "yes" *) m; endmodule
