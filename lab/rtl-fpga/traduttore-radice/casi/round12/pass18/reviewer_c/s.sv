//--- two
module t(input clk, input [31:0] addr, input [31:0] data, output logic hit, output logic [7:0] n); initial hit = 1; always @* hit = addr == 32'h4000_1000 && data == 32'hcafe_0001; always_ff @(posedge clk) if (hit) n <= n + 1; endmodule
//--- one
module t(input clk, input [31:0] addr, input [31:0] data, output logic hit, output logic [7:0] n); initial hit = 1; always @* hit = addr == 32'h4000_1000; always_ff @(posedge clk) if (hit) n <= n + 1; endmodule
//--- half
module t(input clk, input [31:0] addr, output logic hit); initial hit = 1; always @* hit = addr[31:16] == 16'h4000 && addr[15:0] == 16'h1000; endmodule
//--- cat
module t(input clk, input [15:0] a, b, output logic hit); initial hit = 1; always @* hit = {a, b} == 32'h4000_1000; endmodule
//--- cas
module t(input clk, input [31:0] a, output logic hit); initial hit = 1; always @* case (a) 32'h1234_5678: hit = 1; default: hit = 0; endcase endmodule
//--- red
module t(input clk, input [31:0] a, b, output logic hit); initial hit = 1; always @* hit = a + b == 32'h1234_5678; endmodule
//--- slv
module t(input clk, input [31:0] addr, input [3:0] be, input wr, output logic sel); initial sel = 1'b1; always @(*) sel = wr && be == 4'b0110 && addr[31:12] == 20'h40013; endmodule
