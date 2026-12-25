//C clk=2
module t(input clk, input [3:0] d, output logic [7:0] n, output logic [7:0] m);
 logic s; always_ff @(posedge clk) s<=d[0];
 always_ff @(posedge clk) n <= n+8'(s); always_ff @(negedge clk) m<= n^m;
endmodule
