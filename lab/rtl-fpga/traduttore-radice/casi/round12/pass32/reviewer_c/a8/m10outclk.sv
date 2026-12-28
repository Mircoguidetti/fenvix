module g(input clk, output logic q); always_ff @(posedge clk) q <= ~q; endmodule
module t(input clk, input d, output logic o); logic v; initial v = 1'b1; g u(.clk, .q(v)); logic [3:0] c = 0; always_ff @(posedge v) c <= c + 1; assign o = c[0]; endmodule
