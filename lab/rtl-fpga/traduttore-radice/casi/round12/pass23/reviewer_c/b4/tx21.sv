
module tx21(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam logic [7:0] K=8'({<<{8'b00110101}}); assign y=K; assign e=8'b10101100; endmodule 
