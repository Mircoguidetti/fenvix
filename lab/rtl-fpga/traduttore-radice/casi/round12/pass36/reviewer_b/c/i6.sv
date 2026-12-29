module i6(input clk, input we, input [7:0] d, input [1:0] s, output [7:0] z);
reg [7:0] w [0:3]; initial begin w[0]=8'h11; w[3]=8'h55; end
always @(posedge clk) if (we) w[2] <= d;
assign z = w[s];
endmodule
