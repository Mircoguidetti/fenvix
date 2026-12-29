module i4(input clk, input [7:0] a, input [2:0] s, output [7:0] z);
reg [7:0] w [0:7]; initial begin w[0]=8'h11; w[3]=8'h55; w[7]=8'hf0; end
always @(posedge clk) if (a == 8'h55) w[2] <= a ^ s;
assign z = w[s];
endmodule
