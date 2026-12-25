module t(input clk, input [31:0] addr, output logic hit); initial hit = 1; always @* hit = addr[31:16] == 16'h4000 && addr[15:0] == 16'h1000; endmodule
