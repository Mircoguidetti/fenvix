package q9; localparam X=5; endpackage package r9; localparam X=9; endpackage
module ts9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(); import q9::*; import r9::X; return X; endfunction assign y=f(); assign e=9; endmodule 
