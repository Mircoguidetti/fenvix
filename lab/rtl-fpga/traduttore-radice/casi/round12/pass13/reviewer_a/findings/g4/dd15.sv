module dd15(input clk, input [3:0] a, output logic [3:0] q); 
 task t(input [3:0] x, output [3:0] y); y = x + q; endtask logic [3:0] n; always @* t(a, n); always @(posedge clk) q <= n;
endmodule
