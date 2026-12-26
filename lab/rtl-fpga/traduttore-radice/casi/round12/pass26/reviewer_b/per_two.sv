module two(input clk, usb_clk, input [7:0] d, output logic [7:0] q, r); always_ff @(posedge clk) q <= q + d; always_ff @(posedge usb_clk) r <= r ^ d; endmodule
