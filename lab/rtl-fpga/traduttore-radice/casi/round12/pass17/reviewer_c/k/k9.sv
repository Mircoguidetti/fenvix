module t(input [7:0] d, output logic y, z); logic [7:0] m [3]; always_comb begin m[0] = d + 1; m[1] = ~d; m[2] = d ^ 8'h3; y = 8'h7 inside {m}; end assign z = (d + 8'd1) inside {m}; endmodule
