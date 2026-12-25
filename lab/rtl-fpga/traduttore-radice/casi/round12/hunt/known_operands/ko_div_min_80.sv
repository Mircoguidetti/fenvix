module ko_div_min_80(input clk, input m, output logic signed [79:0] w); logic signed [79:0] c, d; always_comb begin c = 80'sh8000_0000_0000_0000_0000; d = -1; w = 6; if (m) w = c / d; end endmodule
