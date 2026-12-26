package q13; class C; static function int f(int a); return a+1; endfunction endclass endpackage package r13; class C; static function int f(int a); return a+2; endfunction endclass endpackage
module tm13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q13::*; import r13::C; assign y=C::f(a); assign e=32'(a)+2; endmodule 
