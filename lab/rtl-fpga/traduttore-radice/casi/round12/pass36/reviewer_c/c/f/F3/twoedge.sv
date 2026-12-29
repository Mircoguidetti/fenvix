module t(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] a, b; always_ff @(negedge clk) a <= d; always_ff @(posedge clk) begin b <= a; q <= b ^ a; end endmodule
