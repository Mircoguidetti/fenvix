
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic tt(input [7:0] x, input int n = 3, output [7:0] y); y = x << n; endtask always_comb begin logic [7:0] m, k; tt(a, , m); tt(.x(b), .y(k)); o = {m, k}; end assign e = {a[4:0], 3'b0, b[4:0], 3'b0};
endmodule
