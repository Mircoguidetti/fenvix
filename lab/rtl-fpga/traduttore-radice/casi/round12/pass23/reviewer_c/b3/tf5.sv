
module tf5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:-4] v; logic signed [2:0] i; assign i=b; always_comb begin v=0; v[i]=1; end assign y=v; wire [2:0] j=b[2:0]+4; assign e=8'd1<<j; endmodule 
