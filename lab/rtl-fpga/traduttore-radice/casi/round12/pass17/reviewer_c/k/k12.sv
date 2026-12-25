module t(input [7:0] d, output logic y, z); localparam logic [7:0] L [3] = '{8'h1, 8'h80, 8'hff}; always_comb case (d) inside L: y = 1; default: y = 0; endcase assign z = 0; endmodule
