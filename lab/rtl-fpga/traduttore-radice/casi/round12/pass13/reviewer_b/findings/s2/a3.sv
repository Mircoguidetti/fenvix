module a3(input clk, input [7:0] a, input e, output logic [7:0] q, z, y);
 task t(input [7:0] x, output [7:0] o); reg [7:0] k; begin k = x ^ 8'h55; if (e) k = k + 1; o = k; end endtask
 always @(posedge clk) t(a, q); always @* t(a+q, z); always @* begin y = 0; if (e) t(z, y); end endmodule
