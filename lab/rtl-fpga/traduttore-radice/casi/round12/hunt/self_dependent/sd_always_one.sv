module sd_always_one(input clk, input [7:0] a, output logic [15:0] y); logic [15:0] x; always_comb begin x[7:0] = a; x[15:8] = x[7:0] + 1; x[3:0] = x[11:8]; end assign y = x; endmodule
