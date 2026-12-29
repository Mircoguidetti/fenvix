module s(input logic clk, input logic [7:0] a[2], output logic [7:0] o); always_ff @(posedge clk) o<=a[0]+a[1]; endmodule
module h3(input logic clk, input logic [7:0] a[4], output logic [7:0] q[2]); s u(.clk,.a(a[0:1]),.o(q[0])); s v(.clk,.a(a[2:3]),.o(q[1])); endmodule
