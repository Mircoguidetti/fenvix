
module tn29(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; always_comb begin y=0; y[15:0]=s*s; end wire [15:0] z={{8{a[7]}},a[7:0]}; wire [15:0] zz=z*z; assign e=zz; endmodule 
