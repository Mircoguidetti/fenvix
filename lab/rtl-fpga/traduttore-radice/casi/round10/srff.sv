module srff(input clk, input set_n, input rst_n, input d, output reg q, output reg [3:0] c);
 always @(posedge clk or negedge set_n or negedge rst_n) if (!rst_n) q <= 0; else if (!set_n) q <= 1; else q <= d; always @(posedge clk or posedge q) if (q) c <= 0; else c <= c + 1;
endmodule
