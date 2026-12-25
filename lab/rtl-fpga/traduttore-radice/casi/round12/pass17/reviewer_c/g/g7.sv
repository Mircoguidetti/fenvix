module t(input clk, input d, output logic q, r); logic s; always @(posedge clk) begin s = d; q <= s; end always @(posedge clk) r <= s; endmodule
