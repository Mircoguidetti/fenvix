module t(input clk, input [3:0] d, output logic [3:0] o, output logic [3:0] n); logic [3:0] x; wire [3:0] w = {x[1:0], x[3:2]}; always_ff @(posedge clk) begin n <= w; x = d; o <= x; end endmodule
