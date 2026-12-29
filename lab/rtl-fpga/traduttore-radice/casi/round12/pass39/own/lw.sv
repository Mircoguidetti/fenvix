module l1(input logic [31:0] d, input longint a, output logic y); assign y = d[64'd31 - a]; endmodule
module l2(input logic [0:31] d, input longint a, output logic y); assign y = d[a]; endmodule
module l3(input logic [0:31] d, input logic [39:0] a, output logic y); assign y = d[40'd31 - a]; endmodule
module l4(input logic [0:31] d, input logic [39:0] a, output logic y); assign y = d[a[4:0]]; endmodule
module l5(input logic [31:0] d, input longint a, b, output logic y); assign y = d[64'd31 - (a - b)]; endmodule
