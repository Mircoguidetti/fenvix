module t(input clk, input [31:0] addr, input [3:0] be, input wr, output logic sel); initial sel = 1'b1; always @(*) sel = wr && be == 4'b0110 && addr[31:12] == 20'h40013; endmodule
