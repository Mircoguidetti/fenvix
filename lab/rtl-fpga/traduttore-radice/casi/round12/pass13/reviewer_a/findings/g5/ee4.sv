module ee4(input clk, en, input [3:0] a, output logic [3:0] q, output logic [7:0] n);
 integer i; always @* begin q = 0; if (en) for (i=0;i<4 && a[i];i=i+1) q[i] = a[3-i]; end
 always @(posedge clk) begin n <= $past(i); end
endmodule
