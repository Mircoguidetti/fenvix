module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] r [0:4]; logic [7:0] f [0:4]; assign f[0]=a^8'(s); assign f[1]=r[1]; assign f[2]=r[2]; assign f[3]=r[3]; assign f[4]=r[4];
logic [1:0] rs = 0; always_ff @(posedge clk) rs <= {rs[0],1'b1}; always_ff @(posedge clk or negedge rs[1]) if(!rs[1]) begin r[1]<=1; r[2]<=2; r[3]<=3; r[4]<=4; end else for(int i=1;i<5;i++) r[i]<=f[i-1]; assign y=f[3]; assign z=f[4];
endmodule
//C clk=2
