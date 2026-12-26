// r6 reg index
module t(input clk, input [3:0] a, output logic [7:0] g); localparam [127:0] T = 128'h00112233445566778899aabbccddeeff; logic [3:0] k = 5; logic [7:0] r; initial r = T[k * 8 +: 8]; always_ff @(posedge clk) begin k <= a; r <= r + k; end assign g = r; endmodule
