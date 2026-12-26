module cj3(input clk, input bit [3:0] x, q, output logic e1, e2,e3,e4,e5);
logic y1,y2,y3,y4,y5; 
always_comb y1 = 1'b0 == (x ==? q); assign e1 = y1 ^ (x!=q);
always_comb y2 = (x ==? q) < 1'b1; assign e2 = y2 ^ (x!=q);
always_comb y3 = 1'b1 - (x ==? q);  assign e3 = y3 ^ (x!=q);
always_comb y4 = 1'b1 ^ (x ==? q); assign e4 = y4 ^ (x!=q);
always_comb y5 = 1'b1 + (x ==? q); assign e5 = y5 ^ (x!=q);
endmodule
