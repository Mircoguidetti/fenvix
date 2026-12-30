module r39(input clk, input [31:0] a, output logic [31:0] y); wire [31:0] #0 t = a; wire logic [3:0][7:0] u = t; always_ff @(posedge clk) y <= {u[0], u[1], u[2], u[3]}; endmodule
