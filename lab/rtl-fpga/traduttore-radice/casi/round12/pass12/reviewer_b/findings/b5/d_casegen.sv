//T d_casegen
module d_casegen(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
for (genvar g=0;g<8;g++) case (g) 0,1: assign y[g]=a[g]; 2: assign y[g]=1; default: assign y[g]=b[g]; endcase assign z=0;
endmodule
