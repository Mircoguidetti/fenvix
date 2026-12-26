
module tc10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); int s; assign s=$signed(a); assign y=en&&(s inside {[-4:4]}); assign e=en&&(a<=4||a>=16'hfffc); endmodule 
