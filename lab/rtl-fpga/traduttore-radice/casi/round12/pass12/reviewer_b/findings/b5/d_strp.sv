//T d_strp
module d_strp(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
sub #("FAST") u(a,y); sub v(b,z[7:0]); assign z[15:8]=0; endmodule module sub #(parameter MODE="SLOW", parameter string S="x")(input [7:0] a,output [7:0] y); if (MODE=="FAST") assign y=a<<1; else assign y=a>>1;
endmodule
