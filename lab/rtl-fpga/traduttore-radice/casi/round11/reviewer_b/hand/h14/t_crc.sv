//C clk=2
module t_crc(input clk, input en, input b, output reg [71:0] c); integer i; always @(posedge clk) if (en) begin c[0] <= b ^ c[71]; for (i = 1; i < 72; i = i + 1) c[i] <= (i == 5 || i == 17 || i == 40) ? c[i-1] ^ b ^ c[71] : c[i-1]; end endmodule
