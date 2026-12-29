module t(input clk, input [3:0] d, output logic [7:0] q); logic [7:0] r = 5; wire [7:0] w = r + 1; logic [7:0] s = w; always @(posedge clk) begin r <= r + d; s <= s ^ w; end assign q = s; endmodule
