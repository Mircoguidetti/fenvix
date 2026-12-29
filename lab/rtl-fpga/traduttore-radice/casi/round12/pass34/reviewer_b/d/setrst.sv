module t(input clk, s_n, r, input [3:0] d, output reg [3:0] q, output reg j, input a, b);
 always @(posedge clk or negedge s_n or posedge r) if (r) q <= 0; else if (!s_n) q <= 4'hf; else q <= d; always @(posedge clk or posedge r) if (r) j <= 0; else case ({a,b}) 2'b01: j<=0; 2'b10: j<=1; 2'b11: j<=~j; endcase
endmodule
