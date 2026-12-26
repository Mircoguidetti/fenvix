module t_sampcmb(input clk, input [7:0] a, output logic [7:0] o, p); wire [7:0] w = a + 1; always_ff @(posedge clk) begin o <= $sampled(w); p <= $past(w) + $past(o); end endmodule
