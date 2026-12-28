module g(input clk, output logic q); always_ff @(posedge clk) q <= ~q; endmodule
module t(input clk, input d, output logic [3:0] o); logic v; initial v = 1'b1; g u(.clk, .q(v)); always_ff @(negedge v) o <= o + 1; endmodule
