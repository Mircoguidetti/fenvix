module t(input clk, input [7:0] d, output logic [7:0] o); let mx(a,b) = (a > b) ? a : b; always_ff @(posedge clk) o <= mx(d, o - 1); endmodule
