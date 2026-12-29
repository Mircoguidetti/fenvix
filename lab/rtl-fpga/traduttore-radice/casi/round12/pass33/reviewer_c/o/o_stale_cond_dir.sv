module t(input clk, input [3:0] d, output logic [3:0] o, output logic [3:0] n); logic [3:0] x; wire [3:0] w = x[0] ? x : 4'd3; always_ff @(posedge clk) begin x = d; n <= w; o <= x; end endmodule
