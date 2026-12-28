module s(input clk, input d, inout wire q); logic r; always_ff @(posedge clk) r <= d; assign q = r; endmodule
module t(input clk, input d, output logic o); wire w; s u(.clk, .d, .q(w)); assign o = w; endmodule
