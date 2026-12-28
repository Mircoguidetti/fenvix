module t(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] r; always_ff @(posedge clk) r <= r & 8'd0; always @(r) o = a; endmodule
