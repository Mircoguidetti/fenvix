module t_ovl(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] s; always_ff @(posedge clk) begin s <= {s[6:0], a[0]}; s[0] <= a[1] ^ s[7]; s[7:6] <= s[1:0]; end assign o = s; endmodule
