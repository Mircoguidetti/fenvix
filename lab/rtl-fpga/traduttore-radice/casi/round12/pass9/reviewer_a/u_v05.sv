module t(input clk, input d, output logic x1,x2); logic a; always_ff @(posedge clk) begin a<=d; x1 <= |(96'(a) & 96'h8000_0000_0000_0000_0000_0001); x2 <= ^(96'(a)); end endmodule
