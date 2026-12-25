module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic c [2]; always_comb begin c = '{0, 0}; if (e) c = '{1, d[0]}; end always_ff @(posedge c[0]) y <= d; endmodule
