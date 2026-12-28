module t(input clk, input [3:0] a, output logic [3:0] o); logic [3:0] r = 4'd5; wire [3:0] w = r ^ 1; always_ff @(posedge clk) begin r <= a; o <= $past(w); end endmodule
