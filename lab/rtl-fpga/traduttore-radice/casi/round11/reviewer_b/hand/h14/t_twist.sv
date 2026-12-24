//C clk=2
module t_twist(input clk, input ld, input [127:0] d, output reg [127:0] s); always @(posedge clk) if (ld) s <= d; else begin s[127:96] <= s[31:0]; s[95:64] <= s[127:96] ^ s[31:0]; s[63:32] <= s[95:64]; s[31:0] <= {s[62:32], s[63]}; end endmodule
