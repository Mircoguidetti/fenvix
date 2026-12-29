module c(input logic [7:0] a, output logic [7:0] o); assign o=a+1; endmodule
module h1(input logic [7:0] a[4], output logic [7:0] q[4]); c u[3:0](.a(a[0:3]),.o(q[0:3])); endmodule
