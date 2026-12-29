module s(input logic clk, input logic [7:0] a[2], output logic [7:0] o); always_ff @(posedge clk) o<=a[0]+a[1]; endmodule
module h4(input logic clk, input logic [7:0] a[4], output logic [7:0] q[2]); for (genvar g=0;g<2;g++) begin:x s u(.clk,.a(a[g*2+:2]),.o(q[g])); end endmodule
