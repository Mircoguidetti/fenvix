module k5(input clk, rst, input [7:0] d, input [2:0] a, output logic [7:0] q, output logic [63:0] flat);
logic [7:0] rf [8]; always @(posedge clk or posedge rst) begin : p integer i; if (rst) for (i = 0; i < 8; i = i + 1) rf[i] <= i * 3; else rf[a] <= rf[a] + d; end
always_comb for (int i = 0; i < 8; i++) flat[i*8 +: 8] = rf[i]; assign q = rf[a ^ 3'd1];
endmodule
