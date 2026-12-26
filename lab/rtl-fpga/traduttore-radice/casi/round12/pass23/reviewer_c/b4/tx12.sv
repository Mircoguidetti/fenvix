
module tx12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef enum {R0,R1} t; localparam t S=R1; localparam K=S.name()=="R1"; assign y=K; assign e=1; endmodule 
