
module tc16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; function automatic logic f(input logic signed [7:0] s); return s inside {[-8'sd4:8'sd4]}; endfunction assign y=en&&f(a); assign e=en&&(a[7:0]<=4||a[7:0]>=8'hfc); endmodule 
