module u(input ck, input rst, input [3:0] x, output reg [3:0] n);  
 task vuoto; begin end endtask
 always @(posedge ck or posedge rst) if (rst) n <= 4'd9; else begin n <= x; vuoto; end
endmodule
module t(input clk, input rst_n, input [3:0] x, output [3:0] y); u a(clk, ~rst_n, x, y); endmodule
