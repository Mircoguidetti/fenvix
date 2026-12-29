module c(input logic [7:0] a, output logic [7:0] o); assign o=a+1; endmodule
module h6(input logic [7:0] a[4], output logic [7:0] q[4]); logic [7:0] x[5]; assign x[0]=a[0]; c u[3:0](.a(x[0:3]),.o(x[1:4])); assign q=x[1:4]; endmodule
