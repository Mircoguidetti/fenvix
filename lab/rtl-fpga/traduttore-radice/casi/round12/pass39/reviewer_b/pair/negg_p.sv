module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] r [0:4]; logic [7:0] f [0:4]; assign f[0]=a^8'(s); assign f[1]=r[1]; assign f[2]=r[2]; assign f[3]=r[3]; assign f[4]=r[4];
wire g = clk | f[1][0]; always_ff @(posedge clk) begin r[1]<=f[0]; r[2]<=f[1]; r[4]<=f[2]; end always_ff @(negedge g) r[3]<=f[2]; assign y=f[3]; assign z=f[4];
endmodule
//C clk=2
