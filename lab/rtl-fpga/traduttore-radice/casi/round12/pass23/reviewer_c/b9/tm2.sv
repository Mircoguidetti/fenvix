package q2; localparam X=5; endpackage
module tm2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam X=3; if(1) begin:g import q2::*; wire [7:0] w=X; assign y=w; end assign e=5; endmodule 
