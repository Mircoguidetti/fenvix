module add(input [7:0] a, input [7:0] b, output [7:0] s); /*verilator no_inline_module*/ assign s = a + b; endmodule
module t(input clk, input [7:0] d, output logic [7:0] y, output logic [7:0] c); wire [7:0] s; add u(c, 8'd3, s); always @(posedge clk) begin c = c ^ d; y <= s; end endmodule
