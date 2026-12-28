module neg(input clk, input d, output reg q, output reg [3:0] sh); reg p,n; always @(posedge clk) p<=d^n; always @(negedge clk) n<=d^p; always @* q=clk?p:n; always @(clk) sh<={sh[2:0],d}; endmodule
