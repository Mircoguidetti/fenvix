//# s12
module t (input clk, input [15:0] a, output logic [31:0] o); int i; logic [7:0] k; always_ff @(posedge clk) begin: b k <= a; for (int i = 0; i < 3; i++) begin logic [3:0] k; k = a[i*4 +: 4]; o[i*8 +: 8] <= k + i; end o[31:24] <= k + i; end initial i = 5; endmodule
