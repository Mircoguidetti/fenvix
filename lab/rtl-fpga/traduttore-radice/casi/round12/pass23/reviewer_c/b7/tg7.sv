
module tg7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; property p; @(posedge clk) s inside {[-128:127]}; endproperty assert property(p) else $error("x"); assign y=1; assign e=1; endmodule 
