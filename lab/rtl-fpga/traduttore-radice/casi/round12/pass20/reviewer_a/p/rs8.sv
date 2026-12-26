
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x, t; always_ff @(posedge clk) begin t = a ^ x; x <= t; t = t + 1; o <= t; end logic [7:0] z, v; always_ff @(posedge clk) begin z <= a ^ z; v <= (a ^ z) + 1; end assign e = v;
endmodule
