module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], k [2]; assign k = '{d, ~d}; always_ff @(posedge clk) begin y <= $past(m[0]) ^ m[1]; m <= k; end endmodule
