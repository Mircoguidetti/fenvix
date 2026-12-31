module t(input clk, rst, load, input [3:0] a, output logic [3:0] q); always @(posedge clk or posedge rst or posedge load) begin if (load) q<=a; else if (rst) q<=0; else q<=q+(clk?1:2); end endmodule
