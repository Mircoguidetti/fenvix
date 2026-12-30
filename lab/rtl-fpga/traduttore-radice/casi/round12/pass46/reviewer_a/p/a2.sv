module a2(input clk, input [31:0] a, output logic [7:0] q, output logic [31:0] r);
 always_ff @(posedge clk) r <= a;
 wire [31:0] w = r & ~r; always @(w) q = 8'd5;
endmodule
