module t(input clk, input [3:0] a, output logic o); logic [3:0] r = 4'd5; always_ff @(posedge clk) begin r <= a; o <= $rose(r[0]); end endmodule
