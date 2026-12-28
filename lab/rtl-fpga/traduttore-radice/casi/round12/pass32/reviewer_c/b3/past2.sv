module t(input clk, input [3:0] a, output logic [3:0] o); logic [3:0] r; initial r = 4'd5; always_ff @(posedge clk) begin r <= a; o <= $past(r); end endmodule
