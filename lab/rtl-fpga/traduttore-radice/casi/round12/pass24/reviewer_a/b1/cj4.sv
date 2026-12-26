module cj4(input clk, input bit [3:0] x, q, input rst_n, output logic e1, e2,e3,e4,e5);
logic y1,y2,y3,y4,y5; logic a; assign a = x ==? q;
always_comb y1 = a ? 0 : 1; assign e1 = y1 ^ (x!=q);
always_comb y2 = ~|{x ==? q}; assign e2 = y2 ^ (x!=q);
always_comb y3 = !((x ==? q) || (x ==? q));  assign e3 = y3 ^ (x!=q);
always_comb y4 = (x ==? q) || rst_n ? 0 : 1; assign e4 = y4 ^ (x!=q && !rst_n);
always_comb y5 = !(rst_n && x ==? q); assign e5 = y5 ^ !(rst_n && x == q);
endmodule
