module s(input clk, input e, input d, output logic q); always_ff @(posedge clk) if (e) q <= d; endmodule
module t(input clk, input e, input [3:0] d, output logic [3:0] o); logic [3:0] w = 4'b1010; for (genvar g = 0; g < 4; g++) s u(.clk, .e, .d(d[g]), .q(w[g])); assign o = w; endmodule
