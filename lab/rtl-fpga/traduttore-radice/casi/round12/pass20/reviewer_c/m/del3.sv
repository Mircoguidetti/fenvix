module buff(input a, output y); and #(1,2) g(y, a, a); endmodule
module t_del3(input clk, input [1:0] a, output logic o); wire w; buff b(a[0] & a[1], w); always @(posedge clk) o <= w; endmodule
