
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic tt(input [3:0] x, output [7:0] y); y = x; endtask always_comb begin o = 0; tt(a, o[15:8]); end assign e = {a[3:0], 8'b0};
endmodule
