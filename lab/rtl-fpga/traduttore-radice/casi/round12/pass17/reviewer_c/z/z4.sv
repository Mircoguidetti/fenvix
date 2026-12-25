module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic c; always_comb begin c = 0; if (e) c = 1; end always_ff @(posedge c) y <= d; endmodule
