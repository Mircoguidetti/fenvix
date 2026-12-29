module c(input logic [7:0] a, output logic [7:0] o); assign o=a+1; endmodule
module sl(input logic [7:0] a[4], output logic [7:0] q[2], output logic [1:0][7:0] r); c u[1:0](.a(a[2:3]),.o(q)); c v[1:0](.a(a[1:2]),.o(r)); endmodule
module sl2(input logic [7:0] a[3:0], output logic [7:0] q[2]);  c u[1:0](.a(a[2:1]),.o(q)); endmodule
