module gb5(input logic clk, input logic [3:0] sel, input logic [15:0] in, output logic o, output tri [3:0] b); assign o=in[sel]; for (genvar i=0;i<4;i++) bufif1 u(b[i],in[i],sel[i]); endmodule
