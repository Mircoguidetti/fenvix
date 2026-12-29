module t(input logic clk, input logic [31:0] a, input logic [14:0] b, output logic [31:0] y1,y2,y3, output logic [14:0] z, output logic [23:0] c);
 always_ff @(posedge clk) begin y1 <= {<<8{a}}; y2 <= {<<{a}}; y3 <= {<<3{a}}; {<<5{z}} <= b; c <= {>>{a[7:0],b[14:7],a[31:24]}}; end
endmodule
