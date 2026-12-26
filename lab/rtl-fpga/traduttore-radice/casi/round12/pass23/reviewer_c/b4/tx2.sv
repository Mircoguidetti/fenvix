
module tx2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam string N="ab"; localparam K=(N=="ab")?{4{1'b1}}:0; assign y=K; assign e=15; endmodule 
