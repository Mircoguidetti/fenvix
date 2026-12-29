module sc5(input logic clk, input logic [3:0] a[2], output logic [3:0] y); always_ff @(posedge clk) y<=a[0]*a[1]; endmodule
module ab5(input logic clk, input logic [3:0] a[8], output logic [3:0] q[4]); for (genvar i=0;i<4;i++) sc5 u(.clk,.a('{a[2*i],a[2*i+1]}),.y(q[i])); endmodule
