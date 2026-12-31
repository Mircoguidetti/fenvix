
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [127:0] r; always_ff @(posedge clk) begin if (en) r[i*8 +: 32] <= a; end assign y = r[j*8 +: 32];
endmodule
