module sc6(input logic clk, input logic [7:0] a[4], output logic [7:0] y[4]); always_ff @(posedge clk) for (int i=0;i<4;i++) y[i]<=a[3-i]; endmodule
module ab6(input logic clk, input logic [3:0][7:0] a, output logic [3:0][7:0] q); logic [7:0] x[4], y[4]; assign {>>{x}}=a; sc6 u(.clk,.a(x),.y); assign q={>>{y}}; endmodule
