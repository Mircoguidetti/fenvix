package q8; localparam X=5; endpackage package r8; localparam X=9; endpackage
module ts8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); if(1) begin:g import q8::*; import r8::X; assign y=X; end assign e=9; endmodule 
