module n31(output [7:0] o); localparam X=1; assign o=X; endmodule
module ts31(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o; n31 u(o); if(1) begin:g wire [7:0] o; assign y=u.X; n31 u(o); end assign e=1; endmodule 
