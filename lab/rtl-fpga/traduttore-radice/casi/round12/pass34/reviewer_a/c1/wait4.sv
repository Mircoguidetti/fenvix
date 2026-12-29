module s(input r, input [3:0] a, output logic [3:0] y); always @(r or posedge a[0] ) y = y+1; endmodule
module t(input clk, input [3:0] a, output logic [3:0] y, z);
 s u(.r(1'b1), .a(4'd3), .y); always @(posedge clk) z <= y + a;
endmodule
