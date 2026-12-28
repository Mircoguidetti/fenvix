module t(input clk, input [3:0] a, output logic [3:0] o); logic [3:0] r = 4'd5; always_ff @(posedge clk) begin r <= a; end always_ff @(negedge clk) o <= $past(r); endmodule
