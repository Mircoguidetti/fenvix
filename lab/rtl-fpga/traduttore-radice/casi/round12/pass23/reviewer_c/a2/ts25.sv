package q25; localparam X=5; endpackage package r25; localparam X=9; endpackage import q25::*; import r25::X; module n25(output [7:0] o); assign o=X; endmodule
module ts25(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o; n25 u(o); assign y=o; assign e=9; endmodule 
