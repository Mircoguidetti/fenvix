module q5(input clk,input [7:0] a,input [7:0] b,output logic [7:0] m,output logic [8:0] s,output logic [15:0] w,output logic v);
 wire [7:0] ab; supply1 vdd; supply0 gnd; assign ab=a&{8{vdd}}|{8{gnd}}; logic [7:0] st[$:0]; 
endmodule
