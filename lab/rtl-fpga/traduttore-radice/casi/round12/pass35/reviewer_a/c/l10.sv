module t(input clk, input [1:0] n, input [7:0] d, output reg [32:1] q); task automatic put(input int j); q[j*8-:8]<=d; endtask always @(posedge clk) put(n+1); endmodule
