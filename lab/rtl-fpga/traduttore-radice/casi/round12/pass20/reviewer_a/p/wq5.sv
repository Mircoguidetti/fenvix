
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [95:0] x; always_ff @(posedge clk) begin x <= x * 3 + w; end assign o = x[95:64]; logic [97:0] y; always_ff @(posedge clk) y <= 96'({y[95:0], 1'b0} + y[95:0] + w); assign e = y[95:64];
endmodule
