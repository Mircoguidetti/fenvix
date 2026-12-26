
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input x, input [7:0] v, output [7:0] r); if (x) r = v; endtask always_ff @(posedge clk) tk(c, a, o[7:0]); assign o[31:8] = 0; logic [7:0] z, y; always_ff @(posedge clk) begin if (c) z = a; y <= z; end assign e = y;
endmodule
