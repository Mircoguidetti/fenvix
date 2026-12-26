package q12; localparam X=5,Z=1; endpackage package r12; localparam X=6; endpackage
module tm12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); if(1) begin:g import q12::*; function automatic int f(int a); import r12::X; return a+X+Z; endfunction assign y=f(1); end assign e=8; endmodule 
