module t(input clk, output logic [15:0] y); logic [15:0] c; always_ff @(posedge clk) begin c <= c * 16'd25173 + 16'd13849; y <= c == 16'd4242 ? 0 : y + 1; end endmodule
