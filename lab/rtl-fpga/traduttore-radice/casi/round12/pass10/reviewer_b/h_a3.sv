module a3(input clk, input [95:0] a, b, input [2:0] k, input en, output logic [96:0] s, output logic gt, lt, eq, output logic [31:0] h, output logic [1:0] sat);
 wire [96:0] t = a + b; wire [96:0] u = ~{1'b0,a} + 1; always_comb begin h = t[96] ? 32'hffff_ffff : t[95 -: 32]; sat = {t[96] ^ en, u[96] ^ k[0]}; end
 always_ff @(posedge clk) begin if (en ^ u[96]) s <= t; gt <= (a > b) ^ t[96]; lt <= $signed(a) < $signed(b) ^ k[1]; eq <= ((a ^ b) == '0) | t[96] & k[2]; end endmodule
