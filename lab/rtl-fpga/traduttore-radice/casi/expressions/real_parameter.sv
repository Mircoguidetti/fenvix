module real_parameter(input clk, output reg [31:0] y, output reg [31:0] w); 
   parameter P = 1.0; parameter Q = 0;
   wire [31:0] a = P ? 1 : 0;
always @(posedge clk) begin y <= a; w <= (0.5 ? 2:3) + Q; end endmodule
