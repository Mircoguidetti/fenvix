module pf1(input clk, input [7:0] b, output logic [63:0] m, n, output logic [31:0] k);
logic [1:0][3:0][7:0] x; 
always_ff @(posedge clk) x[1][3][7:4] <= b[3:0]; 
logic [3:0][7:0] z;
always_ff @(posedge clk) z[3][7:4] <= b[3:0];
logic [1:0][3:0][7:0] w; 
always_ff @(posedge clk) w[1][2][7:4] <= b[3:0];
assign m = x, k = z, n = w;
endmodule
