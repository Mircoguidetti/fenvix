//T d_cast
module d_cast(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
assign y = 8'(16'(a)/16'(a)); assign z = 8'((a+16'd0)/(16'd0+a));
endmodule
