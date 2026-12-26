package q2; localparam X=5; endpackage
module th2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam X=3; if(1) begin:g wire [7:0] w=X; import q2::X; assign y=w; end assign e=3; endmodule 
