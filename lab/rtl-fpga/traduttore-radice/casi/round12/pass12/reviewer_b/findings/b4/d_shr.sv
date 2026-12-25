//T d_shr
module d_shr(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
assign y = a/(8'd1<<i); assign z = (8'd1<<i)/(8'd1<<i);
endmodule
