//// w1 
module w1(input clk, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [31:0] m0; integer i0;
always @(posedge clk) begin for (i0=0; i0<=3; i0=i0+1) if (a3 == i0) m0[i0*8+:8] <= d1; end
always @(posedge clk) begin if (en[3]) m0[a0*8+:8] <= d0; end assign q = m0; endmodule
//// w2 
module w2(input clk, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; 
always @(posedge clk) begin if (a3 == 0) m0[0] <= d1; if (a3 == 1) m0[1] <= d1;  end
always @(posedge clk) begin if (en[3]) m0[a0] <= d0; end assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
//// w3 
module w3(input clk, input rst, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; integer i;
always @(posedge clk) if (rst) for (i=0;i<4;i=i+1) m0[i] <= 0; 
always @(posedge clk) if (en[3]) m0[a0] <= d0; assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
//// w4 
module w4(input clk, input rst, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; integer i;
always @(posedge clk) if (en[3]) m0[a0] <= d0; 
always @(posedge clk) if (rst) for (i=0;i<4;i=i+1) m0[i] <= 0; assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
//// w5 
module w5(input clk, input rst, input [1:0] a0, ra, input [7:0] d0,d1, input [7:0] en, output reg [7:0] q); reg [7:0] m0 [0:3]; integer i;
always @(posedge clk) if (rst) for (i=0;i<4;i=i+1) m0[i] <= 0; else if (en[3]) m0[a0] <= d0; 
always @(posedge clk) begin q <= m0[ra]; if (en[1]) m0[ra][0] <= 1; end endmodule
//// w6 
module w6(input clk, input rst, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; genvar g;
generate for (g=0;g<4;g=g+1) begin : l always @(posedge clk) if (a3==g) m0[g] <= d1; end endgenerate
always @(posedge clk) if (en[3]) m0[a0] <= d0; assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
