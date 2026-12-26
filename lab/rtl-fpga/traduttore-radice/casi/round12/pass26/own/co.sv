//C clk=2
module co(input clk, input [70:0] a, output logic [17:0] y0, y1, y2, y3);
assign y0 = 8'($countones({3{a}}));
assign y1 = 8'($clog2(a[7:0]) + 200);
assign y2 = 8'($bits(a) + 100);
assign y3 = 8'($countones({3{a}}) + 8'd1);
endmodule
