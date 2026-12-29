module c(input logic [7:0] a, output logic [7:0] o); assign o=a+1; endmodule
module h5(input logic [7:0] a[4], output logic [7:0] q[4]); c u[1:0](.a(a[0:1]),.o(q[0:1])); c v[1:0](.a(a[2:3]),.o(q[2:3])); endmodule
