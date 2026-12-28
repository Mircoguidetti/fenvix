module s(input ck = 1'b1, input d, output logic q); always_ff @(posedge ck) q <= d; endmodule
module t(input clk, input d, output logic o); logic v; always_ff @(posedge clk) v <= ~v; s u(.ck(v), .d(~d), .q(o)); endmodule
