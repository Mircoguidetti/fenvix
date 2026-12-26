//# caseitem
module t(input clk, input [7:0] d, output logic [31:0] o); localparam signed [7:0] S = -9; localparam [31:0] B = 7; always_comb case ({24'h0, d}) B + 32'(S / 3): o = 1; default: o = 2; endcase endmodule
