module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] sh [4]; wire [7:0] k = sh[1] + (sh[3] ^ sh[2]);
 always_ff @(posedge clk) begin sh[0] <= a; sh[1] <= sh[0]; sh[2] <= sh[1]; sh[3] <= sh[2]; end
 always_ff @(posedge clk) y <= sh[0] + k + k;
endmodule
