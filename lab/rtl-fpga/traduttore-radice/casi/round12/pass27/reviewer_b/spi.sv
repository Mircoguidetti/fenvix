module spi(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [7:0] o, output [7:0] p, output k, output [2:0] c);
logic [7:0] sr2, so2; logic [2:0] sc2; logic sm2, sk2; wire se2 = !f; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sk2 <= 0; sc2 <= 0; end else if (se2) begin sk2 <= ~sk2; if (sk2) sc2 <= sc2 + 1; end always_ff @(posedge sk2) sr2 <= {sr2[6:0], sm2}; always_ff @(negedge sk2 or negedge rst_n) if (!rst_n) so2 <= 8'hA5; else so2 <= sc2 == 7 ? a : so2 << 1; assign sm2 = so2[7];
assign o = sr2, p = so2, k = sk2, c = sc2;
endmodule
