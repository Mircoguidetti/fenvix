// @ sck rst_n clk=2
module sck(input clk, input rst_n, input start, output sclk, output reg [3:0] n);
always @(posedge clk or negedge rst_n) if (!rst_n) n <= 0; else if (start & n == 0) n <= 8; else if (n != 0) n <= n - 1;
assign sclk = clk & (n != 0);
endmodule
