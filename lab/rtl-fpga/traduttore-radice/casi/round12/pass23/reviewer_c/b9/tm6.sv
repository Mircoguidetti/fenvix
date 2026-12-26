package q6; localparam X=5; endpackage package r6; localparam X=6; endpackage
module tm6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q6::X; if(1) begin:g import r6::X; assign y=X; end assign e=6; endmodule 
