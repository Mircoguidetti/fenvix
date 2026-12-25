module t(input clk, input [7:0] d, input [1:0] i, output logic y, z); logic [7:0] m [4]; always_ff @(posedge clk) begin m[i] = d; y <= 8'h5 inside {m}; end assign z = 0; endmodule
