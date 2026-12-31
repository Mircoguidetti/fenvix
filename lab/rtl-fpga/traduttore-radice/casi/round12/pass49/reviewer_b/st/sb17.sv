module sb17(input clk, input rst, input [7:0] a, output logic [7:0] q); logic [7:0] r = 8'h55; always_ff @(posedge clk) begin if (rst) begin end else begin r <= r ^ a; end end assign q = r; endmodule
