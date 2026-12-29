module sb(input [3:0] x, output [3:0] y); assign y = {x[1:0], x[3:2]}; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o, output logic [3:0] n); wire [3:0] w; logic [3:0] x; sb u(x, w); always_ff @(posedge clk) begin x = d; n <= w; o <= x; end endmodule
