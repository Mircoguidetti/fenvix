
module ta26(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] m[8]; always_ff @(posedge clk) if(en) m[a[2:0]]<=b; logic [7:0] w[4]; assign w=m[2:5]; assign y={w[0],w[3]}; assign e={m[2],m[5]}; endmodule 
