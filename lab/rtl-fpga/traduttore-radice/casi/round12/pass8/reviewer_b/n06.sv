module t(input clk, input [4:0] r, output logic y1,y2,y3,y4,y5);
 logic c,a,b,d,e;
 always_ff @(posedge clk) begin {c,a,b,d,e}<=r; y1<=a&c; y2<=c?b:d; y3<=e&c; y4<=c?d:b; y5<= ~c & a; end
endmodule
