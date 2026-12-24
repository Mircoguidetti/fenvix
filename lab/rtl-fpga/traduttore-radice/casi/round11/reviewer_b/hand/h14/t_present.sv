//C clk=2
module t_present(input clk, input ld, input [79:0] k, output reg [79:0] key, output reg [4:0] rc); always @(posedge clk) if (ld) begin key <= k; rc <= 1; end else begin key <= {key[18:0], key[79:19]}; key[79:76] <= key[18:15] ^ 4'h9; key[19:15] <= key[38:34] ^ rc; rc <= rc + 1; end endmodule
