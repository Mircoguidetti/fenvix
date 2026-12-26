module f4(input clk, c2, input [7:0] d, output logic [7:0] q, r); wire t = 0 & clk; always_ff @(posedge t) q <= d; wire u = 0 & c2; always_ff @(posedge u) r <= d; endmodule
