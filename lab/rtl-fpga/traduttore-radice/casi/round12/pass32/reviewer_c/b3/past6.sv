interface b; logic [3:0] r = 4'd5; endinterface
module t(input clk, input [3:0] a, output logic [3:0] o); b i(); always_ff @(posedge clk) begin i.r <= a; o <= $past(i.r); end endmodule
