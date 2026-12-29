module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] r [0:4]; logic [7:0] f [0:4]; assign f[0]=a^8'(s); assign f[1]=r[1]; assign f[2]=r[2]; assign f[3]=r[3]; assign f[4]=r[4];
function logic [7:0] f(input logic [2:0] k); f = f[k]; endfunction always_ff @(posedge clk) begin r[1]<=a; for(int i=2;i<5;i++) r[i]<=f(3'(i-1)); end assign y=f(s); assign z=f[4];
endmodule
//C clk=2
