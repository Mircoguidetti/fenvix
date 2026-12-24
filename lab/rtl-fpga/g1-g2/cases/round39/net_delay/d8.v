module d8(input wire clk, input wire [7:0] d, output wire [7:0] q);
reg [7:0] r; initial r = 0;
always @(posedge clk) r <= d;
wire [7:0] #7 w = r;
assign q = w;
endmodule
