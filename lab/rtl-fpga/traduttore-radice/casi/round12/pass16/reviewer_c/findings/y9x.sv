module y9x(input clk, input [7:0] d, output logic [7:0] o);
 localparam [7:0] NONE = 8'hxx; always_comb if (d == NONE) o = 8'h55; else o = d;
endmodule
